import 'package:http/http.dart' as http;

class ApiService {
  final String _baseUrl = 'firebase-adminsdk-fbsvc@smart-scan-invoice.iam.gserviceaccount.com'; // TODO: Replace with your backend URL

  Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/$endpoint');
    final response = await http.post(
      url,
      body: data,
    );
    return response;
  }
}
