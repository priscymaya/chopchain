import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AppStarted extends AuthEvent {}

class RegisterUserRequested extends AuthEvent {
  final String id;
  final String name;
  final String phone;
  final String role; // chop_bar, supplier, driver

  const RegisterUserRequested({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
  });

  @override
  List<Object?> get props => [id, name, phone, role];
}

class SignOutRequested extends AuthEvent {}
