import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:yarsoft_scales/yarsoft_scales.dart';
part 'app/theme.dart';
part 'app/fields.dart';
part 'app/station.dart';
part 'app/components.dart';
part 'app/connection_panel.dart';
part 'app/weight_panel.dart';
part 'app/plu_panel.dart';
part 'app/catalog.dart';
part 'app/weighing.dart';
part 'app/connection.dart';

void main() => runApp(const ScalesApp());
