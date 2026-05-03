import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const ScientificCalculatorApp());
}

class ScientificCalculatorApp extends StatelessWidget {
  const ScientificCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Scientific Calculator',
      // Profesyonel Koyu Yeşil Tema Ayarları
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF0B1910), // Çok koyu yeşil (neredeyse siyah) arka plan
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFF69F0AE), // Parlak neon yeşil başlık
            fontSize: 24, 
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String equation = "0";
  String result = "0";
  String expression = "";

  void buttonPressed(String buttonText) {
    setState(() {
      if (buttonText == "AC") {
        equation = "0";
        result = "0";
      } else if (buttonText == "⌫") {
        equation = equation.substring(0, equation.length - 1);
        if (equation.isEmpty) {
          equation = "0";
        }
      } else if (buttonText == "=") {
        expression = equation;
        
        // x işaretini * ile, % işaretini /100 ile değiştir
        expression = expression.replaceAll('x', '*');
        expression = expression.replaceAll('%', '/100');

        // Trigonometrik hesaplamalar için dereceyi radyana çevirme
        expression = expression.replaceAllMapped(
          RegExp(r'(sin|cos|tan)\(([^)]+)\)'),
          (Match m) => '${m[1]}((3.1415926535897932 / 180) * (${m[2]}))'
        );

        try {
          Parser p = Parser();
          Expression exp = p.parse(expression);
          ContextModel cm = ContextModel();
          
          double evalResult = exp.evaluate(EvaluationType.REAL, cm);
          
          result = evalResult.toStringAsFixed(8);
          result = result.replaceAll(RegExp(r'0*$'), '');
          result = result.replaceAll(RegExp(r'\.$'), '');
        } catch (e) {
          result = "Hata";
        }
      } else {
        if (equation == "0" && buttonText != ".") {
          equation = buttonText;
        } else {
          equation = equation + buttonText;
        }
      }
    });
  }

  // Renkleri ayarlayan fonksiyon (Yeşil Tonları)
  Color getButtonColor(String buttonText) {
    if (['+', '-', 'x', '/', '='].contains(buttonText)) {
      return const Color(0xFF00E676); // İşlem butonları: Parlak Canlı Yeşil
    } else if (['sin(', 'cos(', 'tan(', 'log(', 'sqrt(', '^', '(', ')'].contains(buttonText)) {
      return const Color(0xFF1B5E20); // Bilimsel butonlar: Koyu Orman Yeşili
    } else if (buttonText == 'AC' || buttonText == '⌫' || buttonText == '%') {
      return const Color(0xFFA5D6A7); // Silme/Yüzde: Açık Pastel Yeşil
    } else {
      return const Color(0xFF2E7D32); // Sayılar: Standart Yeşil
    }
  }

  // Yazı rengini ayarlayan fonksiyon (Kontrast için)
  Color getTextColor(String buttonText) {
    if (['+', '-', 'x', '/', '=', 'AC', '⌫', '%'].contains(buttonText)) {
      return const Color(0xFF041E10); // Parlak ve açık yeşil butonlarda koyu yazı
    } else {
      return Colors.white; // Koyu yeşil butonlarda beyaz yazı
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> buttons = [
      'sin(', 'cos(', 'tan(', 'log(',
      'sqrt(', '^', '(', ')',
      'AC', '⌫', '%', '/',
      '7', '8', '9', 'x',
      '4', '5', '6', '-',
      '1', '2', '3', '+',
      '.', '0', '00', '='
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Scientific Calculator')),
      body: Column(
        children: <Widget>[
          // Ekran Kısmı (flex: 1 olarak kaldı, daha az yer kaplayacak)
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    equation,
                    style: const TextStyle(fontSize: 32, color: Color(0xFFA5D6A7)),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    result,
                    style: const TextStyle(fontSize: 52, fontWeight: FontWeight.bold, color: Color(0xFF69F0AE)),
                  ),
                ],
              ),
            ),
          ),
          
          // Butonlar Kısmı (flex değerini 2'den 3'e çıkardık ki aşağısı daha geniş olsun)
          Expanded(
            flex: 3, 
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFF0A2B16), 
                borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 15, spreadRadius: 2)],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(), // Ekran sabitlemesi
                itemCount: buttons.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 1.3, // 1.1'den 1.3'e çıkardık. Butonlar artık kare değil, yatay dikdörtgen olacak ve sığacak.
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (BuildContext context, int index) {
                  return ElevatedButton(
                    onPressed: () => buttonPressed(buttons[index]),
                    style: ElevatedButton.styleFrom(
                      elevation: 4,
                      padding: EdgeInsets.zero, // İç boşluğu sıfırladık ki yazılar daha rahat sığsın
                      backgroundColor: getButtonColor(buttons[index]),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      buttons[index],
                      style: TextStyle(
                        fontSize: 19, // Yazı boyutunu 22'den 19'a düşürdük, taşmalar önlendi
                        fontWeight: FontWeight.bold,
                        color: getTextColor(buttons[index]),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }}