import 'package:flutter/material.dart';

import 'app.dart';
import 'core/pb.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final pb = await createPocketBase();
  runApp(NosDoisApp(pb: pb));
}
