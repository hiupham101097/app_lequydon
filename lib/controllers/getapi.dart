import 'dart:convert';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;

import '../main.dart';
import '../models/config_model.dart';
import '../models/setting_model.dart';
import 'app_http_model.dart';

class GetDefaultUrlApi {
  GetDefaultUrlApi();

  Future<AppHttpModel<List<SettingModel>>> fetchSettingUrl() async {
    try {
      var config = getIt.get<ConfigModel>();
      final baseUri = Uri.parse(config.baseUrl);

      // 1. URL endpoint
      final url = Uri(
        scheme: baseUri.scheme,
        host: baseUri.host,
        path: '/app/api/services/sys/SettingInfo/GetSetting',
      );

      // 2. Data gửi trong Body
      final bodyData = {
        "key": "API-URLS",
        "language": "vi",
        "tenantId": tenantDefault,
        "type": "",
        "useCache": false,
      };

      final headers = {'Content-Type': 'application/json', 'accept': '*/*'};

      // 3. Sử dụng http.post và mã hóa json cho body
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(bodyData),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        // Giả sử dữ liệu nằm trong jsonResponse['result'] hoặc jsonResponse['data']
        final content = jsonResponse['result'] ?? [];
        final data = json.decode(content);
        final filteredData = data.where(
          (item) => item['key'] != "" && item['key'] != null,
        );

        final List<SettingModel> settings = List<SettingModel>.from(
          filteredData.map((item) => SettingModel.fromJson(item)),
        );

        return AppHttpModel<List<SettingModel>>(settings);
      } else {
        return AppHttpModel.getError<List<SettingModel>>(
          "Lỗi ${response.statusCode}: ${response.body}",
        );
      }
    } catch (e) {
      return AppHttpModel.getError<List<SettingModel>>(e.toString());
    }
  }
}
