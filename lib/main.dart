import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/spendwise_provider.dart';
import 'ui/spendwise_app.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SpendWiseProvider(),
      child: const SpendWiseApp(),
    ),
  );
}
