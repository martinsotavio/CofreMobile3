import 'package:intl/intl.dart';

abstract final class Formatters {
  static final _dataHora = DateFormat('dd/MM/yyyy HH:mm');
  static final _data = DateFormat('dd/MM/yyyy');

  static String dataHora(DateTime d) => _dataHora.format(d.toLocal());
  static String data(DateTime d) => _data.format(d.toLocal());

  /// "expira em 12 dias", "expira hoje"
  static String diasRestantes(DateTime expiraEm, {DateTime? agora}) {
    final dias = expiraEm.difference(agora ?? DateTime.now()).inDays;
    if (dias <= 0) return 'expira hoje';
    return dias == 1 ? 'expira em 1 dia' : 'expira em $dias dias';
  }
}
