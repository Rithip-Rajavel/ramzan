import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure([List properties = const <dynamic>[]]);
  
  @override
  List<Object?> get props => [];
}

class ServerFailure extends Failure {
  @override
  List<Object?> get props => [];
}

class CacheFailure extends Failure {
  final String message;
  
  const CacheFailure(this.message);
  
  @override
  List<Object?> get props => [message];
}

class NetworkFailure extends Failure {
  @override
  List<Object?> get props => [];
}

class PermissionFailure extends Failure {
  final String message;
  
  const PermissionFailure(this.message);
  
  @override
  List<Object?> get props => [message];
}

class NotificationFailure extends Failure {
  final String message;
  
  const NotificationFailure(this.message);
  
  @override
  List<Object?> get props => [message];
}

class ParseException extends Failure {
  final String message;
  
  const ParseException(this.message);
  
  @override
  List<Object?> get props => [message];
}
