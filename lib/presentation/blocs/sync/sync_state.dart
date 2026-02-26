import 'package:equatable/equatable.dart';

abstract class SyncState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SyncInitial extends SyncState {}
class SyncLoading extends SyncState {
  final String status;
  SyncLoading(this.status);
  @override
  List<Object?> get props => [status];
}
class SyncSuccess extends SyncState {}
class SyncError extends SyncState {
  final String message;
  SyncError(this.message);
  @override
  List<Object?> get props => [message];
}
