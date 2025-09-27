import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/patient_provider.dart';
import 'recording_page.dart';

class PatientDetailPage extends StatelessWidget {
  const PatientDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PatientProvider>(context);

    final patient = provider.selectedPatient;

    if (patient == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Patient Details")),
        body: const Center(child: Text("No patient selected.")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(patient['name'] ?? "Patient Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------- Patient Details ----------------
            Text("Patient Information"),
            const SizedBox(height: 8),
            Text("Name: ${patient['name']}"),
            if (patient['pronouns'] != null)
              Text("Pronouns: ${patient['pronouns']}"),
            if (patient['email'] != null) Text("Email: ${patient['email']}"),
            if (patient['background'] != null)
              Text("Background: ${patient['background']}"),
            if (patient['medical_history'] != null)
              Text("Medical History: ${patient['medical_history']}"),
            if (patient['family_history'] != null)
              Text("Family History: ${patient['family_history']}"),
            if (patient['social_history'] != null)
              Text("Social History: ${patient['social_history']}"),
            if (patient['previous_treatment'] != null)
              Text("Previous Treatment: ${patient['previous_treatment']}"),
            const Divider(height: 32),

            // ---------------- Sessions ----------------
            Text("Sessions"),
            if (provider.sessions.isEmpty)
              const Text("No sessions found.")
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.sessions.length,
                itemBuilder: (context, index) {
                  final session = provider.sessions[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text(session['session_title'] ?? "Session"),
                      subtitle: Text(session['date'] ?? ""),
                      trailing: ElevatedButton(
                        onPressed: () {
                          // Navigate to Recording Page for a new session
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => RecordingPage()),
                          );
                        },
                        child: const Text("New Session"),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
