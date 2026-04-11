import 'package:flutter/foundation.dart';

/// Stato globale per sapere se l'utente corrente è admin.
/// null = non ancora determinato, true/false = valore certo.
final ValueNotifier<bool?> adminState = ValueNotifier(null);

