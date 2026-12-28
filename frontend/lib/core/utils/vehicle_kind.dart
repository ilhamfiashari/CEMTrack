import 'package:flutter/widgets.dart';

import '../theme/app_icons.dart';

/// Model motor yang umum di Indonesia. Server tidak menyimpan jenis kendaraan,
/// jadi ikonnya ditebak dari nama, atau dari kapasitas mesin bila diketahui.
final _motorcycle = RegExp(
  r'\b(motor|sepeda motor|vario|beat|scoopy|genio|pcx|adv|supra|revo|sonic|'
  r'stylo|crf|cb ?\d+\w*|cbr ?\d*\w*|nmax|xmax|aerox|lexi|mio|fino|filano|'
  r'fazzio|gear|freego|jupiter|vixion|byson|xsr ?\d*|mt-? ?\d+|r15|r25|'
  r'vega|satria|gsx\S*|nex|address|smash|ninja|klx|w175|vespa)\b',
  caseSensitive: false,
);

bool isMotorcycle(String name, {int? engineCapacity}) =>
    _motorcycle.hasMatch(name) ||
    (engineCapacity != null && engineCapacity > 0 && engineCapacity <= 250);

IconData vehicleIconOf(String name, {int? engineCapacity}) =>
    isMotorcycle(name, engineCapacity: engineCapacity)
    ? AppIcons.motorcycleFill
    : AppIcons.carProfileFill;
