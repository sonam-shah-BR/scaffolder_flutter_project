import 'package:material_ui/material_ui.dart';

import '../api/tasks_api.dart';
import '../due_date.dart';
import '../theme/tokens.dart';

/// One task: a card with the done checkbox (labelled with the title), the title, and the due date under it. A done
/// task's title is dimmed; done is also shown by the ticked checkbox. While [updating] the checkbox cannot be tapped.
class TaskRow extends StatelessWidget {
  const TaskRow({
    required this.task,
    required this.updating,
    required this.onToggle,
    super.key,
  });

  final Task task;
  final bool updating;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = task.status == TaskStatus.done;
    return Card(
      // Not one merged node: the checkbox carries the title as its label, and the due date is read on its own.
      semanticContainer: false,
      margin: const EdgeInsets.only(bottom: Tokens.spaceSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Tokens.spaceXs,
          vertical: Tokens.spaceSm,
        ),
        child: Row(
          children: [
            Checkbox(
              value: done,
              semanticLabel: task.title,
              onChanged: updating ? null : (_) => onToggle(),
            ),
            const SizedBox(width: Tokens.spaceXs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      task.title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: done ? theme.colorScheme.onSurfaceVariant : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: Tokens.spaceXs),
                  Text(
                    dueDateLine(task.dueDate),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
