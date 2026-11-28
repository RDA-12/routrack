import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/routine/domain/domain.dart';
import 'package:routrack/routine/presentation/bloc/bloc.dart';
import 'package:routrack/routine/presentation/widgets/widgets.dart';

/// Page to shows routine detail
class RoutineDetailPage extends StatefulWidget {
  /// Creates new [RoutineDetailPage]
  const new({required this.id, super.key});

  /// ID of the routine
  final String id;

  @override
  State<RoutineDetailPage> createState() => _RoutineDetailPageState();
}

class _RoutineDetailPageState extends State<RoutineDetailPage> {
  final controller = LoadingOverlayController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => di<SingleRoutineBloc>()
            ..add(
              SingleRoutineSubscribeByIdRequested(widget.id),
            ),
        ),
        BlocProvider(
          create: (context) => di<RoutineMutationBloc>(),
        ),
      ],
      child: LoadingOverlay(
        controller: controller,
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Routine detail'),
          ),
          body: Padding(
            padding: AppSpacing.pagePadding,
            child: BlocListener<RoutineMutationBloc, RoutineMutationState>(
              listener: (context, state) {
                if (state.isUpdating) {
                  controller.show();
                } else {
                  switch (state.notice) {
                    case FailedNoticeUI<Routine>(
                      :final exception,
                      :final operation,
                    ):
                      late final String title;
                      final content = exception.getUserMessage();
                      switch (operation) {
                        case OperationType.create:
                          title = 'Create routine failed';
                        case OperationType.update:
                          title = 'Update routine failed';
                        case OperationType.delete:
                          title = 'Delete routine failed';
                      }
                      controller.transitionToResult(
                        LoadingOverlayResult(
                          title: title,
                          content: content,
                        ),
                      );
                    case UpdatedNoticeUI<Routine>(:final after):
                      controller.transitionToResult(
                        LoadingOverlayResult(
                          title: 'Routine updated',
                          content:
                              'Your "${after.name}" routine '
                              'has been updated.',
                        ),
                      );
                    case CreatedNoticeUI<Routine>():
                    case DeletedNoticeUI<Routine>():
                    case null:
                  }
                }
              },
              child: BlocBuilder<SingleRoutineBloc, SingleRoutineState>(
                builder: (context, state) {
                  switch (state) {
                    case SingleRoutineInitial():
                    case SingleRoutineLoadData():
                      return const Center(
                        child: LoadingIndicator(),
                      );
                    case SingleRoutineLoadSuccess(:final routine):
                      return RoutineDetail(
                        routine: routine,
                        onRoutineSaved: (params) {
                          context.read<RoutineMutationBloc>().add(
                            RoutineMutationUpdateRequested(
                              routine: routine,
                              params: UpdateRoutineParams(
                                id: routine.id,
                                name: params.name,
                                days: params.days,
                              ),
                            ),
                          );
                        },
                      );
                    case SingleRoutineLoadFailed(:final exception):
                      return Center(
                        child: AppExceptionBox(
                          title: 'Failed to load routine data',
                          exception: exception,
                        ),
                      );
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
