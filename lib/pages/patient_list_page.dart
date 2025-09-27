import 'package:flutter/material.dart';
import 'package:medscribe/pages/patient_details.dart';
import 'package:medscribe/providers/patient_provider.dart';
import 'package:medscribe/services/patient_api.dart';
import 'package:provider/provider.dart';

class PatientListPage extends StatelessWidget {
  final String userId;
  const PatientListPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final provider = PatientProvider(
      api: PatientsApi("https://<mock-server>.mock.pstmn.io/api", "mock_auth_token", backendUrl: "https://<mock-server>.mock.pstmn.io/api"),
      userId: userId,
    );

    return ChangeNotifierProvider(
      create: (_) => provider..fetchPatients(),
      child: Consumer<PatientProvider>(
        builder: (context, prov, _) {
          if (prov.loading) return const Center(child: CircularProgressIndicator());
          if (prov.error != null) return Center(child: Text("Error: ${prov.error}"));

          return Scaffold(
            appBar: AppBar(title: const Text("Patients")),
            body: ListView.builder(
              itemCount: prov.patients.length,
              itemBuilder: (context, i) {
                final p = prov.patients[i];
                return ListTile(
                  title: Text(p['name']),
                  subtitle: Text("ID: ${p['id']}"),
                  onTap: () async {
                    await prov.fetchPatientDetails(p['id']);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PatientDetailPage()),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
