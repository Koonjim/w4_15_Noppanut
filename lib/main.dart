import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _snackNameCtrl = TextEditingController();
  final _snackTypeCtrl = TextEditingController();
  final _snackPriceCtrl = TextEditingController();

  void addSnack() async {
    String _name = _snackNameCtrl.text;
    String _type = _snackTypeCtrl.text;
    String _price = _snackPriceCtrl.text;

    print("test111 : $_name : $_type : $_price ");

    try {
      await FirebaseFirestore.instance.collection("snacks").add({
        "snackname": _name,
        "snacktype": _type,
        "snackprice": _price,
      });

      _snackNameCtrl.clear();
      _snackTypeCtrl.clear();
      _snackPriceCtrl.clear();
    } catch (e) {
      print("error : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[400],
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              child: TextField(
                decoration: InputDecoration(
                  labelText: "ชื่อขนม",
                  labelStyle: TextStyle(fontSize: 20),
                  fillColor: Colors.green[200],
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                controller: _snackNameCtrl,
              ),
            ),
            Container(
              padding: EdgeInsets.all(10),
              child: TextField(
                decoration: InputDecoration(
                  labelText: "ประเภทขนม",
                  labelStyle: TextStyle(fontSize: 20),
                  fillColor: Colors.green[200],
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                controller: _snackTypeCtrl,
              ),
            ),
            Container(
              padding: EdgeInsets.all(10),
              child: TextField(
                decoration: InputDecoration(
                  labelText: "ราคา",
                  labelStyle: TextStyle(fontSize: 20),
                  fillColor: Colors.green[200],
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                controller: _snackPriceCtrl,
              ),
            ),
            Container(
              width: 350,

              child: ElevatedButton(
                onPressed: () => addSnack(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[100],
                ),
                child: Text(
                  "บันทึก",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w200),
                ),
              ),
            ),

            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection("snacks")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text(snapshot.error.toString()));
                  }
                  final doc = snapshot.data!.docs;

                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: doc.length,
                    itemBuilder: (context, index) {
                      final snacks = doc[index];
                      final s = snacks.data();

                      //print(s);
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SnackDetailPage(snack: s),
                            ),
                          );
                        },
                        child: Card(child: Text(s["snackname"])),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SnackDetailPage extends StatelessWidget {
  final snack;

  const SnackDetailPage({super.key, required this.snack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[200],
      appBar: AppBar(
        title: Text("รายละเอียดขนม"),
        backgroundColor: Colors.green[400],
      ),
      body: Center(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(5),
              child: Text(snack["snackname"], style: TextStyle(fontSize: 24)),
            ),
            Container(
              padding: EdgeInsets.all(5),
              child: Text(snack['snacktype'], style: TextStyle(fontSize: 24)),
            ),
            Container(
              padding: EdgeInsets.all(5),
              child: Text(snack['snackprice'], style: TextStyle(fontSize: 24)),
            ),


          ],
        ),
      ),
    );
  }
}
