import 'package:flutter/material.dart';

class DeveloperScreen extends StatelessWidget {
  const DeveloperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Developer Info')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle("Dr. Terence K. Johnson"),
          _subtitle(
            "Associate Dean (Academics), MITE\n"
            "Professor – Department of Information Science & Engineering\n"
            "Mangalore Institute of Technology and Engineering (MITE), Mangalore",
          ),
          const SizedBox(height: 8),
          _bodyText(
            "Dr. Terence K. Johnson is a highly respected academician and innovator, serving as the Associate Dean (Academics) and Professor at MITE. "
            "With a deep passion for research and teaching, he has made remarkable contributions to the field of data clustering and intelligent systems.",
          ),
          const SizedBox(height: 8),
          _subheader("Noteworthy Inventions:"),
          _bullet("Enhanced K Strange Points Clustering Algorithm"),
          _bullet("Fuzzy C Strange Points Clustering Algorithm"),
          _bullet(
            "Divisive Hierarchical Bisecting Min Max Clustering Algorithm",
          ),
          _bullet("GA-based Enhanced K Strange Points Clustering Algorithm"),
          _bullet("Bisecting Min Max DBSCAN Algorithm"),

          const Divider(height: 32, thickness: 1),

          _sectionTitle("Sachin Ananthakrishna"),
          _subtitle(
            "Student – Information Science & Engineering\n"
            "Mangalore Institute of Technology and Engineering (MITE)",
          ),
          const SizedBox(height: 8),
          _bodyText(
            "Sachin Ananthakrishna is an enthusiastic and focused engineering student with a deep interest in cybersecurity, especially in penetration testing and ethical hacking. "
            "Constantly exploring the latest tools and trends in the field, he strives to enhance digital safety and contribute to robust cybersecurity practices.",
          ),

          const Divider(height: 32, thickness: 1),

          _sectionTitle("Vighnesh Poojary"),
          _subtitle(
            "Student – Information Science & Engineering\n"
            "Mangalore Institute of Technology and Engineering (MITE)",
          ),
          const SizedBox(height: 8),
          _bodyText(
            "Vighnesh Poojary is a creative and forward-thinking engineering student passionate about cybersecurity, data systems, algorithms, and the broader world of information science. "
            "He excels in prototype development, app and web creation, and thrives on brainstorming innovative solutions.",
          ),
          const SizedBox(height: 8),
          _bodyText(
            "In addition to his technical skills, Vighnesh is an accomplished visual artist, skilled in graphite, charcoal, and color pencil art. "
            "With a perfect balance of technical intellect and creative insight, he aims to develop impactful solutions that blend logic, security, and aesthetics.",
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget _subtitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
    );
  }

  Widget _bodyText(String text) {
    return Text(text, style: const TextStyle(fontSize: 15));
  }

  Widget _subheader(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• ", style: TextStyle(fontSize: 16)),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }
}
