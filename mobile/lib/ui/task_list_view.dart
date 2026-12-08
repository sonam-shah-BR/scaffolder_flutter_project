import 'package:material_ui/material_ui.dart';

import '../api/tasks_api.dart';
import '../task_list.dart';
import '../theme/tokens.dart';
import 'task_row.dart';

/// Space under the list for the floating `+` button (56 dp) and its margin, so it never covers the last row.
const double _fabClearance = Tokens.spaceXl * 2 + Tokens.spaceLg; // design:allow: clearance for the floating + button, made of space tokens, not a design spacing

/// The body of `My tasks`: the filter row, then the list in whichever state [controller] is in (loading, content,
/// empty, filtered empty, load error), with pull to refresh and the next page loaded at the end of the list.
class TaskListView extends StatelessWidget {
  const TaskListView({
    required this.controller,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onToggle,
    required this.onAddTask,
    super.key,
  });

  final TaskListController controller;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final ValueChanged<Task> onToggle;
  final VoidCallback onAddTask;

  /// Asks for the next page when the user scrolls on at the end of the list.
  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.extentAfter > 0) {
      return false;
    }
    final towardsEnd = switch (notification) {
      ScrollUpdateNotification(:final scrollDelta) =>
        scrollDelta != null && scrollDelta > 0,
      OverscrollNotification(:final overscroll) => overscroll > 0,
      _ => false,
    };
    if (towardsEnd) onLoadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final loaded = controller.phase == TaskListPhase.loaded;
        return NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: RefreshIndicator(
            onRefresh: onRefresh,
            notificationPredicate: (n) => loaded && n.depth == 0,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(Tokens.spaceMd),
                  sliver: SliverToBoxAdapter(
                    child: _FilterRow(
                      selected: controller.filter,
                      onSelected: controller.selectFilter,
                    ),
                  ),
                ),
                ..._body(context),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _body(BuildContext context) {
    switch (controller.phase) {
      case TaskListPhase.loading:
        return const [_Placeholders()];
      case TaskListPhase.failed:
        return [
          _CentredMessage(
            heading: 'Could not load tasks',
            detail: 'Check your connection and try again.',
            action: 'Retry',
            onAction: controller.load,
            announce: true,
          ),
        ];
      case TaskListPhase.loaded:
        final tasks = controller.tasks;
        if (tasks.isEmpty) {
          return [
            switch (controller.filter) {
              TaskFilter.all => _CentredMessage(
                heading: 'No tasks yet',
                detail: 'Add your first one.',
                action: 'Add task',
                onAction: onAddTask,
              ),
              TaskFilter.open => const _CentredMessage(
                heading: 'No open tasks',
              ),
              TaskFilter.done => const _CentredMessage(
                heading: 'No done tasks',
              ),
            },
          ];
        }
        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceMd),
            sliver: SliverList.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return TaskRow(
                  key: ValueKey<String>(task.id),
                  task: task,
                  updating: controller.isUpdating(task.id),
                  onToggle: () => onToggle(task),
                );
              },
            ),
          ),
          SliverPadding(
            // Room under the last row (and "Loading more...") so the `+` button never covers it.
            padding: const EdgeInsets.only(bottom: _fabClearance),
            sliver: SliverToBoxAdapter(
              child: controller.loadingMore
                  ? Padding(
                      padding: const EdgeInsets.all(Tokens.spaceSm),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          'Loading more...',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ];
    }
  }
}

/// `All`, `Open`, `Done`: the selected one filled, the others outlined. Equal widths on one line; with large text
/// they wrap onto more lines instead of overflowing.
class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.selected, required this.onSelected});

  final TaskFilter selected;
  final ValueChanged<TaskFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gaps = Tokens.spaceSm * (3 - 1);
        final width = (constraints.maxWidth - gaps) / 3;
        return Wrap(
          spacing: Tokens.spaceSm,
          runSpacing: Tokens.spaceSm,
          children: [
            for (final filter in TaskFilter.values)
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: width),
                child: Semantics(
                  selected: filter == selected,
                  child: filter == selected
                      ? FilledButton(
                          onPressed: () => onSelected(filter),
                          child: Text(filter.label),
                        )
                      : OutlinedButton(
                          onPressed: () => onSelected(filter),
                          child: Text(filter.label),
                        ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Grey rows in place of the list while the first page loads, read out as `Loading tasks`.
class _Placeholders extends StatelessWidget {
  const _Placeholders();

  @override
  Widget build(BuildContext context) {
    final grey = Theme.of(context).colorScheme.outline;
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceMd),
      sliver: SliverToBoxAdapter(
        child: Semantics(
          label: 'Loading tasks',
          liveRegion: true,
          excludeSemantics: true,
          child: Column(
            children: [
              for (var i = 0; i < 5; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: Tokens.spaceSm),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: grey,
                      borderRadius: BorderRadius.circular(Tokens.radiusMd),
                    ),
                    child: const SizedBox(
                      width: double.infinity,
                      height: Tokens.spaceXl * 2,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A centred heading, an optional line under it and an optional full-width button: the empty, filtered-empty and
/// load-error states. It fills the space under the filters and scrolls when the text is large.
class _CentredMessage extends StatelessWidget {
  const _CentredMessage({
    required this.heading,
    this.detail,
    this.action,
    this.onAction,
    this.announce = false,
  });

  final String heading;
  final String? detail;
  final String? action;
  final VoidCallback? onAction;

  /// Whether the message is read out as soon as it shows (the load error).
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = this.detail;
    final action = this.action;
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.all(Tokens.spaceMd),
        child: Center(
          child: Semantics(
            liveRegion: announce,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    heading,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: Tokens.fontWeightSemibold,
                    ),
                  ),
                ),
                if (detail != null) ...[
                  const SizedBox(height: Tokens.spaceSm),
                  Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (action != null) ...[
                  const SizedBox(height: Tokens.spaceLg),
                  FilledButton(onPressed: onAction, child: Text(action)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
