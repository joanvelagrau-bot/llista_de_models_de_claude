import 'package:flutter/material.dart';

import 'colores.dart';
import 'familia_list.dart';
import 'modelo.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Modelos Claude',
      debugShowCheckedModeBanner: false, // quita la etiqueta roja de "DEBUG"
      theme: ThemeData(
        // A partir de este color, Flutter crea los colores de botones, barras...
        colorScheme: ColorScheme.fromSeed(seedColor: Colores.principal),
        scaffoldBackgroundColor: Colores.fondo,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() {
    return _MyHomePageState();
  }
}

class _MyHomePageState extends State<MyHomePage> {
  // Aquí guardo la lectura del JSON.
  // "late" significa que le doy valor un poco más tarde (en initState).
  late Future<List<Familia>> familias;

  @override
  void initState() {
    super.initState();
    // Leo el JSON una sola vez, al abrir la app
    familias = cargarFamilias();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colores.oscuro,
        foregroundColor: Colores.fondo, // color del texto de la barra
        centerTitle: true,
        title: const Column(
          children: [
            Text(
              'Modelos Claude',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              'Haiku · Sonnet · Opus · Fable',
              style: TextStyle(fontSize: 13, color: Colores.principal),
            ),
          ],
        ),
      ),
      // FutureBuilder espera a que termine de leerse el JSON
      // y, según cómo haya ido, enseña una cosa u otra.
      body: FutureBuilder<List<Familia>>(
        future: familias,
        builder: (context, snapshot) {
          // Si ha habido un error, lo enseño en pantalla
          if (snapshot.hasError) {
            return Center(
              child: Text('No se ha podido leer modelos.json:\n${snapshot.error}'),
            );
          }
          // Si todavía está leyendo, enseño la rueda de carga
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          // Si ya está, enseño la lista de familias
          return FamiliaList(snapshot.data!);
        },
      ),
    );
  }
}
