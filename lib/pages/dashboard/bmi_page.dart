import 'package:fitness/model/sharedpref_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BmiPage extends StatefulWidget {
  const BmiPage({super.key});

  @override
  State<BmiPage> createState() => _BmiPageState();
}

class _BmiPageState extends State<BmiPage> {
  double weight = 0;
  double height = 0;
  double bmi = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    double w = await PrefsService.getWeight();
    double h = await PrefsService.getHeight();
    setState(() {
      weight = w;
      height = h;
      if (height > 0) {
        double heightM = height / 100;
        bmi = weight / (heightM * heightM);
      }
      _isLoading = false;
    });
  }

  String getBMICategory(double bmi) {
    if (bmi < 16) return "Severely Underweight";
    if (bmi < 18.5) return "Underweight";
    if (bmi < 25) return "Normal";
    if (bmi < 30) return "Overweight";
    return "Obese";
  }

  Color getCategoryColor(double bmi) {
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final category = getBMICategory(bmi);
    final color = getCategoryColor(bmi);

    return Scaffold(
      appBar: AppBar(
        title: const Text("BMI Details"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BMI Display Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.2), color.withOpacity(0.1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Text("Your Current BMI", style: GoogleFonts.poppins(fontSize: 18, color: Colors.black87)),
                  Text(
                    bmi.toStringAsFixed(1),
                    style: GoogleFonts.poppins(
                      fontSize: 64, 
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    category,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            
            // Stats Row
            Row(
              children: [
                _buildStatCard("Weight", "${weight.toStringAsFixed(1)} kg", Icons.monitor_weight_outlined),
                const SizedBox(width: 15),
                _buildStatCard("Height", "${height.toStringAsFixed(0)} cm", Icons.height_outlined),
              ],
            ),
            
            const SizedBox(height: 35),
            
            // BMI Information Table
            Text(
              "BMI Categories Information",
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _buildBMIRangeInfo("Underweight", "< 18.5", Colors.blue),
            _buildBMIRangeInfo("Normal Weight", "18.5 – 24.9", Colors.green),
            _buildBMIRangeInfo("Overweight", "25.0 – 29.9", Colors.orange),
            _buildBMIRangeInfo("Obesity Class I", "30.0 – 34.9", Colors.redAccent),
            _buildBMIRangeInfo("Obesity Class II", "35.0 – 39.9", Colors.red),
            _buildBMIRangeInfo("Obesity Class III", "≥ 40.0", Colors.purple),
            
            const SizedBox(height: 30),
            
            // Health Note
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "BMI is a simple index of weight-for-height that is commonly used to classify underweight, overweight and obesity in adults.",
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.deepPurpleAccent, size: 30),
            const SizedBox(height: 10),
            Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label, style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildBMIRangeInfo(String category, String range, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(category, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
          Text(range, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
