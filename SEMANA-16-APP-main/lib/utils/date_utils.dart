import 'package:intl/intl.dart';


String fmt(DateTime dt) => DateFormat('yyyy-MM-dd HH:mm').format(dt.toLocal());