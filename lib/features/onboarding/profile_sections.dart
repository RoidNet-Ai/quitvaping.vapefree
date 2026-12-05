import 'package:material_ui/material_ui.dart';

import '../../core/engine.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/utils/format.dart';

String _unitKey(VapeType t) => switch (t) {
  VapeType.disposable => 'unitDisposable',
  VapeType.pod => 'unitPod',
  VapeType.liquid => 'unitLiquid',
};

String _typeKey(VapeType t) => switch (t) {
  VapeType.disposable => 'typeDisposable',
  VapeType.pod => 'typePod',
  VapeType.liquid => 'typeLiquid',
};

/// Vape type, weekly use, cost and currency, plus tunable estimates.
class HabitSection extends StatefulWidget {
  const HabitSection({super.key, required this.value, required this.onChanged});

  final Profile value;
  final ValueChanged<Profile> onChanged;

  @override
  State<HabitSection> createState() => _HabitSectionState();
}

class _HabitSectionState extends State<HabitSection> {
  late final TextEditingController _cost;
  late final TextEditingController _puffs;
  late final TextEditingController _nicotine;

  Profile get v => widget.value;

  @override
  void initState() {
    super.initState();
    _cost = TextEditingController(text: _num(v.costPerUnit));
    _puffs = TextEditingController(text: '${v.puffsPerUnit}');
    _nicotine = TextEditingController(text: '${v.nicotineMgPerUnit}');
  }

  @override
  void dispose() {
    _cost.dispose();
    _puffs.dispose();
    _nicotine.dispose();
    super.dispose();
  }

  String _num(double d) =>
      d == d.roundToDouble() ? d.toInt().toString() : d.toString();

  void _pickType(VapeType t) {
    final d = VapeDefaults.of(t);
    _cost.text = _num(d.cost);
    _puffs.text = '${d.puffs}';
    _nicotine.text = '${d.nicotineMg}';
    widget.onChanged(
      v.copyWith(
        vapeType: t,
        costPerUnit: d.cost,
        puffsPerUnit: d.puffs,
        nicotineMgPerUnit: d.nicotineMg,
        unitsPerWeek: d.perWeek,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unit = context.tr(_unitKey(v.vapeType));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('vapeType'), style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in VapeType.values)
              ChoiceChip(
                label: Text(context.tr(_typeKey(t))),
                selected: v.vapeType == t,
                onSelected: (_) => _pickType(t),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          context.tr('unitsPerWeek', {'unit': unit}),
          style: theme.textTheme.titleSmall,
        ),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: v.unitsPerWeek.clamp(0.5, 30),
                min: 0.5,
                max: 30,
                divisions: 59,
                onChanged: (x) => widget.onChanged(v.copyWith(unitsPerWeek: x)),
              ),
            ),
            SizedBox(
              width: 48,
              child: Text(
                formatCount(context, v.unitsPerWeek),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _cost,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: context.tr('costPerUnit')),
          onChanged: (s) {
            final x = double.tryParse(normalizeNumeric(s));
            if (x != null && x >= 0 && x <= 1000000) {
              widget.onChanged(v.copyWith(costPerUnit: x));
            }
          },
        ),
        const SizedBox(height: 16),
        Text(context.tr('currency'), style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in Currency.all)
              ChoiceChip(
                label: Text(c.code),
                selected: v.currency == c.code,
                onSelected: (_) =>
                    widget.onChanged(v.copyWith(currency: c.code)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(context.tr('advanced')),
          children: [
            TextField(
              controller: _puffs,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.tr('puffsPerUnit'),
              ),
              onChanged: (s) {
                final x = int.tryParse(normalizeNumeric(s));
                if (x != null && x >= 0 && x <= 100000) {
                  widget.onChanged(v.copyWith(puffsPerUnit: x));
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nicotine,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.tr('nicotinePerUnit'),
              ),
              onChanged: (s) {
                final x = int.tryParse(normalizeNumeric(s));
                if (x != null && x >= 0 && x <= 1000) {
                  widget.onChanged(v.copyWith(nicotineMgPerUnit: x));
                }
              },
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('estimatesNote'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ],
    );
  }
}

/// Quit time: right now or a picked date and time.
class QuitTimeSection extends StatelessWidget {
  const QuitTimeSection({
    super.key,
    required this.value,
    required this.now,
    required this.onChanged,
  });

  final Profile value;
  final DateTime now;
  final ValueChanged<Profile> onChanged;

  Future<void> _pick(BuildContext context) async {
    final initial = value.quitAt ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: now.subtract(const Duration(days: 365 * 3)),
      lastDate: now,
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;
    var picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (picked.isAfter(now)) picked = now;
    onChanged(value.copyWith(quitAtMs: picked.millisecondsSinceEpoch));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = value.quitAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => onChanged(
                  value.copyWith(quitAtMs: now.millisecondsSinceEpoch),
                ),
                icon: const Icon(Icons.bolt_rounded),
                label: Text(context.tr('quitNow')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pick(context),
                icon: const Icon(Icons.event_rounded),
                label: Text(context.tr('quitPick')),
              ),
            ),
          ],
        ),
        if (q != null) ...[
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.schedule_rounded,
                color: theme.colorScheme.primary,
              ),
              title: Text(context.tr('quitAt')),
              subtitle: Text(formatDate(context, q, withTime: true)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Suggested reasons plus the user's own.
class ReasonsSection extends StatefulWidget {
  const ReasonsSection({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Profile value;
  final ValueChanged<Profile> onChanged;

  @override
  State<ReasonsSection> createState() => _ReasonsSectionState();
}

class _ReasonsSectionState extends State<ReasonsSection> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<String> get _reasons => widget.value.reasons;

  void _toggle(String text, bool on) {
    final next = [..._reasons]..remove(text);
    if (on) next.add(text);
    widget.onChanged(widget.value.copyWith(reasons: next));
  }

  void _addCustom() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    if (!_reasons.contains(text)) _toggle(text, true);
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = [for (final k in reasonKeys) context.tr(k)];
    final custom = _reasons.where((r) => !suggestions.contains(r)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in suggestions)
              FilterChip(
                label: Text(s),
                selected: _reasons.contains(s),
                onSelected: (on) => _toggle(s, on),
              ),
            for (final s in custom)
              InputChip(
                label: Text(s),
                selected: true,
                onDeleted: () => _toggle(s, false),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addCustom(),
                decoration: InputDecoration(
                  hintText: context.tr('reasonsHint'),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              onPressed: _addCustom,
              icon: const Icon(Icons.add_rounded),
              tooltip: context.tr('add'),
            ),
          ],
        ),
      ],
    );
  }
}
