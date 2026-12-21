import 'dart:convert';
import 'dart:js_interop';
import 'package:flutter/material.dart';

// fetch funkcija iz pregledaca, bez dodatnih paketa (radi na webu)
@JS('fetch')
external JSPromise<Odgovor> fetchSaInterneta(JSString adresa);

extension type Odgovor(JSObject _) implements JSObject {
  external int get status;
  external JSPromise<JSString> text();
}

void main() => runApp(const MaterialApp(
    debugShowCheckedModeBanner: false, home: Korisnici()));

class Korisnici extends StatefulWidget {
  const Korisnici({super.key});
  @override
  State<Korisnici> createState() => _KorisniciState();
}

class _KorisniciState extends State<Korisnici> {
  late Future<List<dynamic>> podaci;

  @override
  void initState() {
    super.initState();
    podaci = preuzmi();
  }

  Future<List<dynamic>> preuzmi() async {
    final odgovor = await fetchSaInterneta(
            'https://jsonplaceholder.typicode.com/users'.toJS)
        .toDart
        .timeout(const Duration(seconds: 10));
    if (odgovor.status != 200) {
      throw Exception('Greska ${odgovor.status}');
    }
    final tekst = (await odgovor.text().toDart).toDart;
    return jsonDecode(tekst) as List<dynamic>;
  }

  void osvezi() => setState(() {
        podaci = preuzmi();
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Korisnici sa interneta'),
        actions: [
          IconButton(onPressed: osvezi, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: podaci,
        builder: (context, stanje) {
          if (stanje.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (stanje.hasError) {
            return Center(
              child: FilledButton(
                onPressed: osvezi,
                child: const Text('Preuzimanje nije uspelo. Probaj ponovo'),
              ),
            );
          }
          final lista = stanje.data!;
          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (context, i) {
              final k = lista[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text(k['name'][0])),
                  title: Text(k['name']),
                  subtitle: Text('${k['email']}\n${k['address']['city']}'),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
