import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secondary_sales/core/error/error_text.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/auth/domain/entities/auth_user.dart';
import 'package:secondary_sales/features/auth/domain/usecases/get_signed_in_user_usecase.dart';
import 'package:secondary_sales/features/auth/domain/usecases/logout_usecase.dart';
import 'package:secondary_sales/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_event.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockSignIn extends Mock implements SignInUseCase {}

class _MockSignedInUser extends Mock implements GetSignedInUserUseCase {}

class _MockLogout extends Mock implements LogoutUseCase {}

void main() {
  late _MockSignIn signIn;
  late _MockSignedInUser signedInUser;
  late _MockLogout logout;

  const user = AuthUser(id: 1, name: 'Mithun', login: 'm@x.com', role: 'distributor');

  setUp(() {
    signIn = _MockSignIn();
    signedInUser = _MockSignedInUser();
    logout = _MockLogout();
  });

  AuthBloc build() => AuthBloc(signInUseCase: signIn, getSignedInUserUseCase: signedInUser, logoutUseCase: logout);

  blocTest<AuthBloc, AuthState>(
    'a kept session opens as Authenticated',
    setUp: () => when(() => signedInUser()).thenAnswer((_) async => user),
    build: build,
    act: (bloc) => bloc.add(const AuthCheckRequested()),
    expect: () => [const Authenticated(user)],
  );

  blocTest<AuthBloc, AuthState>(
    'no session opens as Unauthenticated',
    setUp: () => when(() => signedInUser()).thenAnswer((_) async => null),
    build: build,
    act: (bloc) => bloc.add(const AuthCheckRequested()),
    expect: () => [const Unauthenticated()],
  );

  blocTest<AuthBloc, AuthState>(
    'signing in shows loading, then the user',
    setUp: () => when(
      () => signIn(username: any(named: 'username'), password: any(named: 'password')),
    ).thenAnswer((_) async => const Right(user)),
    build: build,
    act: (bloc) => bloc.add(const LoginSubmitted(username: 'm@x.com', password: 'secret')),
    expect: () => [const AuthLoading(), const Authenticated(user)],
  );

  blocTest<AuthBloc, AuthState>(
    'a failed sign-in carries the reason',
    setUp: () => when(
      () => signIn(username: any(named: 'username'), password: any(named: 'password')),
    ).thenAnswer((_) async => const Left(ServerFailure('Wrong password'))),
    build: build,
    act: (bloc) => bloc.add(const LoginSubmitted(username: 'm@x.com', password: 'nope')),
    expect: () => [const AuthLoading(), const Unauthenticated(error: 'Wrong password')],
  );

  blocTest<AuthBloc, AuthState>(
    'logout clears the session',
    setUp: () => when(() => logout()).thenAnswer((_) async {}),
    build: build,
    seed: () => const Authenticated(user),
    act: (bloc) => bloc.add(const LogoutRequested()),
    expect: () => [const AuthLoading(), const Unauthenticated()],
  );

  blocTest<AuthBloc, AuthState>(
    'an expired session signs out with its reason',
    build: build,
    seed: () => const Authenticated(user),
    act: (bloc) => bloc.add(const AuthSessionExpired()),
    expect: () => [const Unauthenticated(error: ErrorText.sessionExpired)],
  );
}
