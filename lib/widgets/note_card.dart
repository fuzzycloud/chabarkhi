import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../theme.dart';

enum NoteAction { pin, archive, trash, restore, delete }

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onOpen,
    required this.onAction,
    required this.onToggle,
  });
  final Note note;
  final VoidCallback onOpen;
  final ValueChanged<NoteAction> onAction;
  final ValueChanged<CheckItem> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return HeroMode(
      enabled: !MediaQuery.disableAnimationsOf(context),
      child: Hero(
        tag: 'note-${note.id}',
        child: Material(
          color: paperColor(context, note.color),
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: note.color == 0
                      ? colors.outlineVariant
                      : Colors.transparent,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(18, 12, 10, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            note.displayTitle,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontSize: 16),
                          ),
                        ),
                      ),
                      PopupMenuButton<NoteAction>(
                        tooltip: 'Note options',
                        icon: Icon(
                          note.pinned
                              ? Icons.push_pin_rounded
                              : Icons.more_horiz_rounded,
                          size: 18,
                          color: colors.onSurfaceVariant,
                        ),
                        onSelected: onAction,
                        itemBuilder: (context) => [
                          if (!note.trashed) ...[
                            PopupMenuItem(
                              value: NoteAction.pin,
                              child: Text(note.pinned ? 'Unpin' : 'Pin to top'),
                            ),
                            PopupMenuItem(
                              value: NoteAction.archive,
                              child: Text(
                                note.archived ? 'Unarchive' : 'Archive',
                              ),
                            ),
                            const PopupMenuItem(
                              value: NoteAction.trash,
                              child: Text('Move to trash'),
                            ),
                          ] else ...[
                            const PopupMenuItem(
                              value: NoteAction.restore,
                              child: Text('Restore'),
                            ),
                            const PopupMenuItem(
                              value: NoteAction.delete,
                              child: Text('Delete forever'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  if (note.body.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 8,
                        right: 8,
                        bottom: 8,
                      ),
                      child: Text(
                        note.body,
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  if (note.isList) ...[
                    const SizedBox(height: 8),
                    for (final item in note.items.take(5))
                      _CheckPreview(
                        item: item,
                        enabled: !note.trashed,
                        onToggle: () => onToggle(item),
                      ),
                    if (note.items.length > 5)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          '+${note.items.length - 5} more',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.checklist_rounded,
                          size: 15,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${note.completedCount} of ${note.items.length} done',
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    const SizedBox(height: 14),
                    Text(
                      _date(note.updatedAt),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _date(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    }
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

class _CheckPreview extends StatelessWidget {
  const _CheckPreview({
    required this.item,
    required this.onToggle,
    required this.enabled,
  });
  final CheckItem item;
  final VoidCallback onToggle;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Semantics(
    checked: item.done,
    label: item.text,
    child: InkWell(
      onTap: enabled ? onToggle : null,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ExcludeSemantics(
              child: AnimatedSwitcher(
                duration: motionDuration(context, 160),
                child: Icon(
                  item.done
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  key: ValueKey(item.done),
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: ExcludeSemantics(
                child: Text(
                  item.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    decoration: item.done ? TextDecoration.lineThrough : null,
                    color: item.done
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : null,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    ),
  );
}
