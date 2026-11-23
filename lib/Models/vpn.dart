
class Vpn {
  final String HostName;
  final String IP;
  final int Score;
  final int Ping;
  final int Speed;
  final String CountryLong;
  final String CountryShort;
  final int NumVpnSessions;
  final int Uptime;
  final int TotalUsers;
  final int TotalTraffic;
  final String LogType;
  final String Operator;
  final String Message;
  final String OpenVPNConfigDataBase64;

  Vpn({
    required this.HostName,
    required this.IP,
    required this.Score,
    required this.Ping,
    required this.Speed,
    required this.CountryLong,
    required this.CountryShort,
    required this.NumVpnSessions,
    required this.Uptime,
    required this.TotalUsers,
    required this.TotalTraffic,
    required this.LogType,
    required this.Operator,
    required this.Message,
    required this.OpenVPNConfigDataBase64,
  });

  factory Vpn.fromJson(Map<String, dynamic> json) {
    return Vpn(
      HostName: json['HostName']?.toString() ?? '',
      IP: json['IP']?.toString() ?? '',
      Score: int.tryParse('${json['Score']}') ?? 0,
      Ping: int.tryParse('${json['Ping']}') ?? 0,
      Speed: int.tryParse('${json['Speed']}') ?? 0,
      CountryLong: json['CountryLong']?.toString() ?? '',
      CountryShort: json['CountryShort']?.toString() ?? '',
      NumVpnSessions:
      int.tryParse('${json['NumVpnSessions']}') ?? 0,
      Uptime: int.tryParse('${json['Uptime']}') ?? 0,
      TotalUsers: int.tryParse('${json['TotalUsers']}') ?? 0,
      TotalTraffic: int.tryParse('${json['TotalTraffic']}') ?? 0,
      LogType: json['LogType']?.toString() ?? '',
      Operator: json['Operator']?.toString() ?? '',
      Message: json['Message']?.toString() ?? '',
      OpenVPNConfigDataBase64:
      (json['OpenVPNConfigDataBase64'] ??
          json['OpenVPN_ConfigData_Base64'] ??
          json['OpenVPN_ConfigDataBase64'])
          ?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'HostName': HostName,
      'IP': IP,
      'Score': Score,
      'Ping': Ping,
      'Speed': Speed,
      'CountryLong': CountryLong,
      'CountryShort': CountryShort,
      'NumVpnSessions': NumVpnSessions,
      'Uptime': Uptime,
      'TotalUsers': TotalUsers,
      'TotalTraffic': TotalTraffic,
      'LogType': LogType,
      'Operator': Operator,
      'Message': Message,
      'OpenVPNConfigDataBase64': OpenVPNConfigDataBase64,
    };
  }
}
