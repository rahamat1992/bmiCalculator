import 'package:flutter/material.dart';

class BMICalculator extends StatefulWidget {
  const BMICalculator({super.key});

  @override
  State<BMICalculator> createState() => _BMICalculatorState();
}

class _BMICalculatorState extends State<BMICalculator> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _inchController = TextEditingController();

  String weightUnit = 'kg'; // kg or lb
  String heightUnit = 'cm'; // cm, m, ft
  double? bmi;
  String? category;

  Color getColorForCategory(String cat) {
    switch (cat) {
      case 'Underweight':
        return Colors.blue;
      case 'Normal':
        return Colors.green;
      case 'Overweight':
        return Colors.orange;
      case 'Obese':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void calculateBMI() {
    try {
      double weight = double.tryParse(_weightController.text) ?? 0;
      double height = 0;

      if (weight <= 0) {
        showError('Please enter valid weight');
        return;
      }

      // Convert height to meters
      if (heightUnit == 'cm') {
        height = (double.tryParse(_heightController.text) ?? 0) / 100;
      } else if (heightUnit == 'm') {
        height = double.tryParse(_heightController.text) ?? 0;
      } else if (heightUnit == 'ft') {
        double feet = double.tryParse(_heightController.text) ?? 0;
        double inches = double.tryParse(_inchController.text) ?? 0;
        // carry inches over 12
        if (inches >= 12) {
          feet += (inches ~/ 12);
          inches = inches % 12;
          _heightController.text = feet.toString();
          _inchController.text = inches.toString();
        }
        height = ((feet * 12) + inches) * 0.0254;
      }

      if (height <= 0) {
        showError('Please enter valid height');
        return;
      }

      // Convert weight to kg if lb
      if (weightUnit == 'lb') {
        weight = weight * 0.453592;
      }

      double bmiValue = weight / (height * height);
      setState(() {
        bmi = bmiValue;
        if (bmiValue < 18.5) {
          category = 'Underweight';
        } else if (bmiValue < 25) {
          category = 'Normal';
        } else if (bmiValue < 30) {
          category = 'Overweight';
        } else {
          category = 'Obese';
        }
      });
    } catch (e) {
      showError('Invalid input!');
    }
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.redAccent,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("BMI Calculator"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Weight input
            const Text("Weight", style: TextStyle(fontSize: 18)),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightController,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                    const InputDecoration(hintText: "Enter weight"),
                  ),
                ),
                const SizedBox(width: 10),
                ToggleButtons(
                  isSelected: [weightUnit == 'kg', weightUnit == 'lb'],
                  onPressed: (index) {
                    setState(() {
                      weightUnit = index == 0 ? 'kg' : 'lb';
                    });
                  },
                  children: const [
                    Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text("kg")),
                    Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text("lb")),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Height input
            const Text("Height", style: TextStyle(fontSize: 18)),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _heightController,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                    const InputDecoration(hintText: "Enter height"),
                  ),
                ),
                const SizedBox(width: 10),
                ToggleButtons(
                  isSelected: [
                    heightUnit == 'cm',
                    heightUnit == 'm',
                    heightUnit == 'ft'
                  ],
                  onPressed: (index) {
                    setState(() {
                      heightUnit = ['cm', 'm', 'ft'][index];
                    });
                  },
                  children: const [
                    Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text("cm")),
                    Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text("m")),
                    Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text("ft+in")),
                  ],
                ),
              ],
            ),

            // inch input only if ft selected
            if (heightUnit == 'ft') ...[
              const SizedBox(height: 10),
              TextField(
                controller: _inchController,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(hintText: "Inches"),
              ),
            ],

            const SizedBox(height: 20),

            Center(
              child: ElevatedButton(
                onPressed: calculateBMI,
                child: const Text("Calculate BMI"),
              ),
            ),
            const SizedBox(height: 20),

            if (bmi != null && category != null)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        "Your BMI: ${bmi!.toStringAsFixed(1)}",
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Chip(
                        label: Text(
                          category!,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: getColorForCategory(category!),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
