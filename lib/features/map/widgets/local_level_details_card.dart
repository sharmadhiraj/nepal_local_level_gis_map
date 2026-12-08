import 'package:material_ui/material_ui.dart';
import 'package:nepal_local_level_gis_map/models/local_level.dart';

class LocalLevelDetailsCard extends StatelessWidget {
  const LocalLevelDetailsCard({required this.localLevel, required this.onClose, super.key});

  final LocalLevel localLevel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTitleRow(textTheme),
            _buildFact("Type", localLevel.type.label),
            _buildFact("District", localLevel.district),
            _buildFact("Province", localLevel.province.label),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleRow(TextTheme textTheme) {
    return Row(
      children: [
        Expanded(
          child: Text(localLevel.name, style: textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        IconButton(tooltip: "Close details", icon: const Icon(Icons.close), onPressed: onClose),
      ],
    );
  }

  Widget _buildFact(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, right: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label)),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
