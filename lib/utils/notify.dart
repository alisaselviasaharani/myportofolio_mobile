import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/services/notification_state.dart';
import 'package:provider/provider.dart';

// tambah notifikasi dari mana saja, aman walau NotificationState tidak ada
void pushNotification(BuildContext context, String title, String body) {
  try {
    context.read<NotificationState>().add(title, body);
  } on ProviderNotFoundException {
    // tidak ada NotificationState di widget tree, lewati
  }
}
