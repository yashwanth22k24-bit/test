import 'package:material_ui/material_ui.dart';

import '../models/feeling.dart';

/// Interactive calming activity screen (built in M4).
class CalmScreen extends StatelessWidget {
  const CalmScreen({super.key, this.feeling = Feeling.joy});

  final Feeling feeling;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Calm · ${feeling.label}')));
  }
}
