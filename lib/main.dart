import 'package:flutter/material.dart';
import 'package:medscribe/providers/recording_provider.dart';
import 'package:medscribe/services/records_api.dart';
import 'package:medscribe/services/upload_service.dart';
import 'package:provider/provider.dart';
import 'pages/recording_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => RecordingState(
            recordsApi: RecordsApi(
              "https://<mock-server>.mock.pstmn.io/api", // baseUrl
              "your_mock_auth_token",                   // authToken
            ),
            uploadApi: UploadApi(),
            userId: "user_123",          // mock/test userId
            patientId: "patient_123",    // mock/test patientId
            patientName: "John Doe",     // mock/test patientName
            templateId: "new_patient_visit", // one of your template IDs
          )..init(), // initialize recorder + Hive box
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedScribe',
      home: RecordingPage(),
    );
  }
}
