import 'package:flutter/material.dart';

import '../../models/content.dart';
import '../../services/firestore_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';

/// How one field of a content document is edited.
enum _Kind { text, multiline, number, list, choice }

class _Field {
  final String key;
  final String label;
  final _Kind kind;
  final List<String> choices;
  const _Field(this.key, this.label, [this.kind = _Kind.text, this.choices = const []]);
}

/// Describes one content collection so a single list + dialog can edit all four.
class _ContentType {
  final String label;
  final String collection;
  final IconData icon;
  final List<_Field> fields;
  final Stream<List<({String id, String title, String subtitle, Map<String, dynamic> data})>>
      Function() stream;
  const _ContentType(this.label, this.collection, this.icon, this.fields, this.stream);
}

final _types = <_ContentType>[
  _ContentType(
    'Impact Stories',
    'impactStories',
    Icons.auto_stories_outlined,
    const [
      _Field('title', 'Title'),
      _Field('clientType', 'Client type', _Kind.choice, impactFilters),
      _Field('programme', 'Programme'),
      _Field('participants', 'Participants', _Kind.number),
      _Field('objective', 'Objective', _Kind.multiline),
      _Field('activities', 'Activities', _Kind.multiline),
      _Field('outcome', 'Outcome', _Kind.multiline),
      _Field('relatedService', 'Related service'),
      _Field('tags', 'Filters (comma separated)', _Kind.list),
      _Field('imageUrl', 'Photo URL (optional)'),
      _Field('order', 'Display order', _Kind.number),
    ],
    () => Db.impactStories().map((l) => [
          for (final s in l)
            (
              id: s.id,
              title: s.title,
              subtitle: '${s.clientType} • ${s.programme} • ${s.participants} participants',
              data: s.toMap(),
            )
        ]),
  ),
  _ContentType(
    'Insights',
    'articles',
    Icons.article_outlined,
    const [
      _Field('title', 'Title'),
      _Field('category', 'Category', _Kind.choice, insightCategories),
      _Field('type', 'Content type', _Kind.choice, insightTypes),
      _Field('summary', 'Summary', _Kind.multiline),
      _Field('body', 'Body', _Kind.multiline),
      _Field('author', 'Author'),
      _Field('readMinutes', 'Reading time (minutes)', _Kind.number),
    ],
    () => Db.articles().map((l) => [
          for (final a in l)
            (
              id: a.id,
              title: a.title,
              subtitle: '${a.type} • ${a.category} • ${shortDate(a.publishedAt)}',
              data: a.toMap()..remove('publishedAt'),
            )
        ]),
  ),
  _ContentType(
    'Programmes',
    'programmes',
    Icons.event_note_outlined,
    const [
      _Field('title', 'Title'),
      _Field('service', 'Service category'),
      _Field('kind', 'Pricing', _Kind.choice, ['Corporate', 'Public']),
      _Field('price', 'Price per participant (Public only, RM)', _Kind.number),
      _Field('description', 'Description', _Kind.multiline),
      _Field('objectives', 'Learning objectives (comma separated)', _Kind.list),
      _Field('audience', 'Target audience'),
      _Field('duration', 'Duration'),
      _Field('participants', 'Number of participants'),
      _Field('deliveryMode', 'Delivery mode'),
      _Field('modules', 'Modules (comma separated)', _Kind.list),
      _Field('trainer', 'Trainer'),
      _Field('order', 'Display order', _Kind.number),
    ],
    () => Db.programmes().map((l) => [
          for (final p in l)
            (
              id: p.id,
              title: p.title,
              subtitle:
                  '${p.kind} • ${p.service} • ${p.isPublic ? money(p.price) : 'Request a quote'}',
              data: p.toMap(),
            )
        ]),
  ),
  _ContentType(
    'Testimonials',
    'testimonials',
    Icons.format_quote_outlined,
    const [
      _Field('quote', 'Quote', _Kind.multiline),
      _Field('source', 'Who said it (e.g. Workshop participant)'),
      _Field('programme', 'Programme'),
      _Field('order', 'Display order', _Kind.number),
    ],
    () => Db.testimonials().map((l) => [
          for (final t in l)
            (
              id: t.id,
              title: '"${t.quote}"',
              subtitle: '${t.source} • ${t.programme}',
              data: t.toMap(),
            )
        ]),
  ),
];

/// Admin tab for the editorial content shown on the public site.
class ContentTab extends StatefulWidget {
  const ContentTab({super.key});

  @override
  State<ContentTab> createState() => _ContentTabState();
}

class _ContentTabState extends State<ContentTab> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final type = _types[_selected];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<int>(
              segments: [
                for (var i = 0; i < _types.length; i++)
                  ButtonSegment(
                      value: i, icon: Icon(_types[i].icon), label: Text(_types[i].label)),
              ],
              selected: {_selected},
              onSelectionChanged: (s) => setState(() => _selected = s.first),
            ),
            FilledButton.icon(
              onPressed: () => _edit(context, type, null),
              icon: const Icon(Icons.add),
              label: Text('Add ${type.label.toLowerCase()}'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: StreamView(
            key: ValueKey(type.collection),
            stream: type.stream(),
            builder: (context, items) => items.isEmpty
                ? EmptyState(
                    icon: type.icon,
                    title: 'Nothing here yet',
                    message: 'Use "Seed demo data" on the Overview tab or add an item.',
                  )
                : ListView(
                    children: [
                      for (final item in items)
                        Card(
                          child: ListTile(
                            leading: Icon(type.icon, color: brandPurple),
                            title: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                            subtitle: Text(item.subtitle),
                            trailing: Wrap(children: [
                              IconButton(
                                tooltip: 'Edit',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => _edit(context, type, item),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _delete(context, type, item.id),
                              ),
                            ]),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, _ContentType type, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this item?'),
        content: const Text('It will disappear from the public site straight away.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: danger),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Db.deleteContent(type.collection, id);
    } catch (e) {
      if (context.mounted) showSnack(context, 'Could not delete: $e');
    }
  }

  Future<void> _edit(
    BuildContext context,
    _ContentType type,
    ({String id, String title, String subtitle, Map<String, dynamic> data})? item,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) => _ContentDialog(type: type, id: item?.id ?? '', initial: item?.data ?? {}),
    );
  }
}

class _ContentDialog extends StatefulWidget {
  final _ContentType type;
  final String id;
  final Map<String, dynamic> initial;
  const _ContentDialog({required this.type, required this.id, required this.initial});

  @override
  State<_ContentDialog> createState() => _ContentDialogState();
}

class _ContentDialogState extends State<_ContentDialog> {
  final _form = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{};
  final _choices = <String, String>{};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final f in widget.type.fields) {
      final v = widget.initial[f.key];
      if (f.kind == _Kind.choice) {
        _choices[f.key] = f.choices.contains(v) ? v as String : f.choices.first;
      } else {
        final text = v is List
            ? v.join(', ')
            : v is num
                ? (v == v.roundToDouble() ? v.toInt().toString() : v.toString())
                : (v ?? '').toString();
        _controllers[f.key] = TextEditingController(text: text);
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final data = <String, dynamic>{};
    for (final f in widget.type.fields) {
      switch (f.kind) {
        case _Kind.choice:
          data[f.key] = _choices[f.key];
        case _Kind.number:
          data[f.key] = num.tryParse(_controllers[f.key]!.text.trim()) ?? 0;
        case _Kind.list:
          data[f.key] = _controllers[f.key]!
              .text
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
        case _Kind.text:
        case _Kind.multiline:
          data[f.key] = _controllers[f.key]!.text.trim();
      }
    }
    if (widget.type.collection == 'articles' && widget.id.isEmpty) {
      data['publishedAt'] = DateTime.now();
    }
    setState(() => _saving = true);
    try {
      await Db.saveContent(widget.type.collection, widget.id, data);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        showSnack(context, 'Could not save: $e');
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.id.isEmpty ? 'Add' : 'Edit'} ${widget.type.label.toLowerCase()}'),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _form,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final f in widget.type.fields) ...[
                if (f.kind == _Kind.choice)
                  DropdownButtonFormField<String>(
                    initialValue: _choices[f.key],
                    decoration: InputDecoration(labelText: f.label),
                    items: [for (final c in f.choices) DropdownMenuItem(value: c, child: Text(c))],
                    onChanged: (v) => setState(() => _choices[f.key] = v ?? _choices[f.key]!),
                  )
                else
                  TextFormField(
                    controller: _controllers[f.key],
                    minLines: f.kind == _Kind.multiline ? 3 : 1,
                    maxLines: f.kind == _Kind.multiline ? 8 : 1,
                    keyboardType: f.kind == _Kind.number
                        ? const TextInputType.numberWithOptions(decimal: true)
                        : null,
                    decoration: InputDecoration(labelText: f.label),
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (f.key == widget.type.fields.first.key && value.isEmpty) {
                        return 'Required';
                      }
                      if (f.kind == _Kind.number && value.isNotEmpty && num.tryParse(value) == null) {
                        return 'Enter a number';
                      }
                      return null;
                    },
                  ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save'),
        ),
      ],
    );
  }
}
