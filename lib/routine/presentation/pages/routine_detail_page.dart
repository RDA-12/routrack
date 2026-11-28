import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:routrack/common/common.dart';
import 'package:routrack/progress/progress.dart';
import 'package:routrack/routine/presentation/widgets/widgets.dart';

/// Page to shows routine detail
class RoutineDetailPage extends StatelessWidget {
  /// Creates new [RoutineDetailPage]
  const new({required this.id, super.key});

  /// ID of the routine
  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          di<RoutineProgressBloc>()..add(RoutineProgressSubscribeRequested(id)),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Routine detail'),
        ),
        body: Padding(
          padding: AppSpacing.pagePadding,
          child: BlocBuilder<RoutineProgressBloc, RoutineProgressState>(
            builder: (context, state) {
              switch (state) {
                case RoutineProgressInitial():
                case RoutineProgressLoadData():
                  return const Center(
                    child: LoadingIndicator(),
                  );
                case RoutineProgressLoadSuccess(
                  :final progress,
                  :final displayedMonth,
                  :final canGoPrevious,
                  :final canGoNext,
                ):
                  return RoutineDetail(
                    progress: progress,
                    displayedMonth: displayedMonth,
                    canGoPrevious: canGoPrevious,
                    canGoNext: canGoNext,
                    onPreviousMonth: () {
                      context.read<RoutineProgressBloc>().add(
                        RoutineProgressMonthChanged(
                          DateTime(
                            displayedMonth.year,
                            displayedMonth.month - 1,
                          ),
                        ),
                      );
                    },
                    onNextMonth: () {
                      context.read<RoutineProgressBloc>().add(
                        RoutineProgressMonthChanged(
                          DateTime(
                            displayedMonth.year,
                            displayedMonth.month + 1,
                          ),
                        ),
                      );
                    },
                  );
                case RoutineProgressLoadFailed(:final exception):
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
    );
  }
}
