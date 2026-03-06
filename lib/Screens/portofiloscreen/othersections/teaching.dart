import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:faculty_app1/Model/techingmodel.dart';

int totalTeachingAvg = 0;
TeachingExeData? selectedteachingdata;

class TeachingPage extends StatefulWidget {
  const TeachingPage({super.key});

  @override
  State<TeachingPage> createState() => _TeachingPageState();
}

class _TeachingPageState extends State<TeachingPage> {
  final TextEditingController userIdController = TextEditingController();

  // Controllers for all sections
  final s1A = List.generate(4, (_) => TextEditingController());
  final s1B = List.generate(4, (_) => TextEditingController());
  final s2Feedback = List.generate(4, (_) => TextEditingController());
  final s3A = List.generate(4, (_) => TextEditingController());
  final s3B = List.generate(4, (_) => TextEditingController());
  final s4A = List.generate(4, (_) => TextEditingController());
  final s4B = List.generate(4, (_) => TextEditingController());

  final s1Points = List.filled(4, 0.0);
  final s2Points = List.filled(4, 0.0);
  final s3Points = List.filled(4, 0.0);
  final s4Points = List.filled(4, 0.0);

  double s1Avg = 0, s2Avg = 0, s3Avg = 0, s4Avg = 0;

  @override
  void dispose() {
    for (var c in s1A + s1B + s2Feedback + s3A + s3B + s4A + s4B) {
      c.dispose();
    }
    super.dispose();
  }

  double calculatePoints(double percent) {
    if (percent >= 95) return 20;
    if (percent >= 85) return 15;
    if (percent >= 75) return 10;
    if (percent >= 70) return 5;
    return 0;
  }

  double calculateFeedbackPoints(double percent) {
    if (percent >= 80) return 20;
    if (percent >= 70) return 15;
    if (percent >= 60) return 10;
    if (percent >= 50) return 5;
    return 0;
  }

  Color pointColor(double p) {
    if (p >= 20) return Colors.green;
    if (p >= 10) return Colors.orange;
    if (p > 0) return Colors.red;
    return Colors.grey;
  }

  double avg(List<double> p) {
    final valid = p.where((e) => e > 0).toList();
    if (valid.isEmpty) return 0;
    return valid.reduce((a, b) => a + b) / valid.length;
  }

  Widget numberInput(TextEditingController c) => SizedBox(
        width: 120,
        child: TextField(
          controller: c,
          readOnly: true,
          decoration: InputDecoration(
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
          ),
        ),
      );

  // ======================= UI =======================
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          children: [
            SizedBox(
              width: 220,
              child: TextField(
                controller: userIdController,
                decoration: const InputDecoration(
                  labelText: "Enter User ID",
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: loadTeachingDataByUserId,
              child: const Text("GO"),
            ),
          ],
        ),
        if (selectedteachingdata != null) ...[
          const SizedBox(height: 16),
          Text(
            "Employee Name : ${selectedteachingdata!.username}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
        ],
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF7A18), Color(0xFFFFB347)],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            "SECTION 1 : Teaching (80 Points)",
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        const SizedBox(height: 24),
        buildABSection(
            "1.1 Course Average Pass Percentage (Theory Only)",
            "≥95% – 20 pts, ≥85 & <95 – 15 pts, ≥75 & <85 – 10 pts, ≥70 & <75 – 5 pts",
            s1A,
            s1B,
            s1Points,
            s1Avg,
            () => setState(() => s1Avg = avg(s1Points))),
        buildFeedbackSection(
            "1.2 Course Feedback (Theory Only)",
            "≥80% – 20 pts, ≥70 & <80 – 15 pts, ≥60 & <70 – 10 pts, ≥50 & <60 – 5 pts",
            s2Feedback,
            s2Points,
            s2Avg,
            () => setState(() => s2Avg = avg(s2Points))),
        buildABSection(
            "1.3 Proctoring Students Average Pass Percentage",
            "≥80% – 20 pts, ≥70 & <80 – 15 pts, ≥60 & <70 – 10 pts, ≥50 & <60 – 5 pts",
            s3A,
            s3B,
            s3Points,
            s3Avg,
            () => setState(() => s3Avg = avg(s3Points))),
        buildABSection(
            "1.4 CO Attainment (Theory Only)",
            "100% – 20 pts, 80% – 15 pts, 60% – 10 pts, 40% – 5 pts",
            s4A,
            s4B,
            s4Points,
            s4Avg,
            () => setState(() => s4Avg = avg(s4Points))),
        const SizedBox(height: 24),
        buildSummaryTable(),
      ]),
    );
  }

  // ======================= BUILDERS =======================
  Widget buildABSection(String title, String note, List<TextEditingController> aCtrls,
      List<TextEditingController> bCtrls, List<double> points, double savedAvg, VoidCallback onSave) {
    const rowsCount = 4;
    return buildContainer(
        title,
        note,
        List.generate(rowsCount, (i) {
          final a = double.tryParse(aCtrls[i].text) ?? 0;
          final b = double.tryParse(bCtrls[i].text) ?? 0;
          final percent = a == 0 ? 0.0 : (b / a) * 100;
          points[i] = calculatePoints(percent);

          return [
            Text("${i + 1}"),
            Text(selectedteachingdata == null ? "_" : selectedteachingdata!.username),
            Text(selectedteachingdata == null ? "_" : selectedteachingdata!.coursename[i]),
            numberInput(aCtrls[i]),
            numberInput(bCtrls[i]),
            Text(percent == 0 ? "-" : percent.toStringAsFixed(1)),
            Text(points[i] == 0 ? "-" : points[i].toString(), style: TextStyle(color: pointColor(points[i]))),
            Text(i == rowsCount - 1 && savedAvg != 0 ? savedAvg.toStringAsFixed(1) : "-"),
          ];
        }),
        onSave);
  }

  Widget buildFeedbackSection(String title, String note, List<TextEditingController> ctrls,
      List<double> points, double savedAvg, VoidCallback onSave) {
    const rowsCount = 4;
    final aCtrls = List.generate(rowsCount, (_) => TextEditingController());

    return buildContainer(
        title,
        note,
        List.generate(rowsCount, (i) {
          final percent = double.tryParse(ctrls[i].text) ?? 0;
          points[i] = calculateFeedbackPoints(percent);

          return [
            Text("${i + 1}"),
            Text(selectedteachingdata == null ? "_" : selectedteachingdata!.username),
            Text(selectedteachingdata == null ? "_" : selectedteachingdata!.coursename[i]),
            SizedBox(width: 100, child: TextField(controller: aCtrls[i], readOnly: true, enableInteractiveSelection: false, decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true))),
            const SizedBox.shrink(),
            SizedBox(width: 100, child: TextField(controller: ctrls[i], keyboardType: TextInputType.number, decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true))),
            Text(points[i] == 0 ? "-" : points[i].toString(), style: TextStyle(color: pointColor(points[i]))),
            Text(i == rowsCount - 1 && savedAvg != 0 ? savedAvg.toStringAsFixed(1) : "-"),
          ];
        }),
        onSave);
  }

  Widget buildContainer(String title, String note, List<List<Widget>> rows, VoidCallback onSave) {
    return Container(
      margin: const EdgeInsets.only(bottom: 28),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(note, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(const Color(0xFFFFE0B2)),
            columns: const [
              DataColumn(label: Text("S.No")),
              DataColumn(label: Text("Course Name")),
              DataColumn(label: Text("Sem-Branch-Sec")),
              DataColumn(label: Text("No.of Students Appeared(A)")),
              DataColumn(label: Text("No.of Students Passed (B)")),
              DataColumn(label: Text("Pass Percentage (B/A*100)")),
              DataColumn(label: Text("Points Claimed")),
              DataColumn(label: Text("Average Points")),
            ],
            rows: rows.map((r) => DataRow(cells: r.map(DataCell.new).toList())).toList(),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: onSave,
            child: const Text("Save Section"),
          ),
        ),
      ]),
    );
  }

  Widget buildSummaryTable() {
    final sections = ["1.1 Pass %", "1.2 Feedback", "1.3 Proctoring", "1.4 CO Attainment"];
    final averages = [s1Avg, s2Avg, s3Avg, s4Avg];
    totalTeachingAvg = averages.reduce((a, b) => a + b).toInt();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F7FA),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("Teaching Summary", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        DataTable(
          headingRowColor: MaterialStateProperty.all(const Color(0xFFB2EBF2)),
          columns: const [DataColumn(label: Text("Section")), DataColumn(label: Text("Average Points"))],
          rows: [
            ...List.generate(
                sections.length,
                (i) => DataRow(cells: [
                      DataCell(Text(sections[i])),
                      DataCell(Text(averages[i] == 0 ? "-" : averages[i].toStringAsFixed(1))),
                    ])),
            DataRow(
              color: MaterialStateProperty.all(Colors.green.shade100),
              cells: [
                const DataCell(Text("TOTAL TEACHING Average Points", style: TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(totalTeachingAvg == 0 ? "-" : totalTeachingAvg.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
              ],
            ),
          ],
        ),
      ]),
    );
  }

  // ======================= BACKEND FETCH =======================
  void loadTeachingDataByUserId() async {
    final userId = userIdController.text.trim();
    if (userId.isEmpty) return;

    try {
      // S1 fetch
      final urlS1 = Uri.parse('https://faculty-portofilo-backend.onrender.com/api/upload/s1/$userId');
      final respS1 = await http.get(urlS1);
      if (respS1.statusCode != 200) throw Exception("S1 fetch failed");
      final dataS1 = jsonDecode(respS1.body)['data'];
      for (int i = 0; i < dataS1.length && i < 4; i++) {
        s1A[i].text = dataS1[i]['appearedA'].toString();
        s1B[i].text = dataS1[i]['passedB'].toString();
      }

      // S2 fetch
      final urlS2 = Uri.parse('https://faculty-portofilo-backend.onrender.com/api/upload/s2/$userId');
      final respS2 = await http.get(urlS2);
      if (respS2.statusCode != 200) throw Exception("S2 fetch failed");
      final dataS2 = jsonDecode(respS2.body)['data'];
      for (int i = 0; i < dataS2.length && i < 4; i++) {
        s2Feedback[i].text = dataS2[i]['feedbackPercent'].toString();
      }

      // S3 fetch
      final urlS3 = Uri.parse('https://faculty-portofilo-backend.onrender.com/api/upload/s3/$userId');
      final respS3 = await http.get(urlS3);
      if (respS3.statusCode != 200) throw Exception("S3 fetch failed");
      final dataS3 = jsonDecode(respS3.body)['data'];
      for (int i = 0; i < dataS3.length && i < 4; i++) {
        s3A[i].text = dataS3[i]['appearedA'].toString();
        s3B[i].text = dataS3[i]['passedB'].toString();
      }

      // S4 fetch
      final urlS4 = Uri.parse('https://faculty-portofilo-backend.onrender.com/api/upload/s4/$userId');
      final respS4 = await http.get(urlS4);
      if (respS4.statusCode != 200) throw Exception("S4 fetch failed");
      final dataS4 = jsonDecode(respS4.body)['data'];
      for (int i = 0; i < dataS4.length && i < 4; i++) {
        s4A[i].text = dataS4[i]['attainmentA'].toString();
        s4B[i].text = dataS4[i]['attainmentB'].toString();
      }

      setState(() {});
    } catch (e) {
      print("Error fetching data: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error fetching data from backend")),
      );
    }
  }
}