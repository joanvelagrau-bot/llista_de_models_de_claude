import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'colores.dart';
import 'imagen_familia.dart';
import 'modelo.dart';

// La pantalla que se abre al tocar una tarjeta.
// De arriba abajo tiene:
//   1. Los datos de la versión elegida (imagen, precio, enlace, nota...)
//   2. La barra para elegir la versión
//   3. La barra para poner tu calificación (las estrellas)
//   4. El texto "Sobre el modelo"
class FamiliaDetailPage extends StatefulWidget {
  final Familia familia;

  const FamiliaDetailPage(this.familia, {super.key});

  @override
  State<FamiliaDetailPage> createState() {
    return _FamiliaDetailPageState();
  }
}

class _FamiliaDetailPageState extends State<FamiliaDetailPage> {
  // Posición de la barra de versiones (0 = la versión más antigua).
  int indiceVersion = 0;

  // Valor de la barra de calificación (de 0 a 10).
  double sliderValue = 10;

  // initState se ejecuta una sola vez, al abrir la pantalla.
  @override
  void initState() {
    super.initState();
    // Empiezo en la versión más nueva, que es la última de la lista
    indiceVersion = widget.familia.versiones.length - 1;
    // La barra de calificación empieza con la nota que ya tiene esa versión
    sliderValue = versionElegida().calificacion.toDouble();
  }

  // Devuelve la versión que está marcada en la barra de versiones.
  Version versionElegida() {
    return widget.familia.versiones[indiceVersion];
  }

  // Se llama cada vez que muevo la barra de versiones.
  void cambiarVersion(double valor) {
    setState(() {
      indiceVersion = valor.round(); // round() pasa 2.0 a 2
      // La barra de calificación se pone con la nota de la nueva versión
      sliderValue = versionElegida().calificacion.toDouble();
    });
  }

  // Abre la página oficial de la versión en el navegador.
  Future<void> abrirEnlace() async {
    Uri direccion = Uri.parse(versionElegida().url);
    bool abierto = false;

    // try / catch: si algo falla, la app no se cierra
    try {
      abierto = await launchUrl(direccion, mode: LaunchMode.externalApplication);
    } catch (error) {
      abierto = false;
    }

    // Si no se ha podido abrir, aviso abajo con un mensaje
    if (!abierto && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se ha podido abrir el enlace')),
      );
    }
  }

  // ------------------------------------------------------------------
  // CALIFICACIÓN (basada en el ejemplo Digimon)
  // ------------------------------------------------------------------

  // Guarda la nota de la barra en la versión elegida.
  void guardarNota() {
    setState(() {
      versionElegida().calificacion = sliderValue.toInt();
    });
  }

  // Botón "Guardar": si la nota es menor que 5, primero sale un aviso.
  // Si no, se guarda directamente.
  void updateRating() {
    if (sliderValue < 5) {
      ratingErrorDialog();
    } else {
      guardarNota();
    }
  }

  // La ventanita que sale si la nota es menor que 5.
  // Avisa, pero deja que el usuario la guarde si de verdad quiere.
  Future<void> ratingErrorDialog() async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('¿Seguro?'),
          content: const Text(
            '¡Venga, que no está tan mal!\n'
            'Le vas a poner menos de un 5. ¿La guardas igualmente?',
          ),
          actions: [
            // Opción 1: no guarda nada y cierra la ventanita
            TextButton(
              child: const Text('Volver a intentarlo'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            // Opción 2: guarda la nota aunque sea baja y cierra la ventanita
            TextButton(
              child: const Text('Guardar igualmente'),
              onPressed: () {
                guardarNota();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------------
  // PARTE 1: LOS DATOS DE LA VERSIÓN
  // ------------------------------------------------------------------

  Widget get datosVersion {
    Version version = versionElegida();
    Color color = colorDeFamilia(widget.familia.familia);

    // Preparo las líneas de datos.
    // La nota solo la añado si esa versión tiene una.
    List<Widget> lineas = [];
    lineas.add(dato(Icons.payments_outlined, version.textoPrecio()));
    lineas.add(dato(Icons.input, 'Contexto: ${version.textoContexto()}'));
    lineas.add(dato(Icons.output, 'Salida máxima: ${version.textoSalida()}'));
    if (version.nota != '') {
      lineas.add(dato(Icons.info_outline, version.nota));
    }

    return Container(
      width: double.infinity,
      color: Colores.claro, // fondo beige
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          ImagenFamilia(widget.familia, 120),
          const SizedBox(height: 12),
          // Nombre de la versión, por ejemplo "Claude Opus 5.5"
          Text(
            version.nombre,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          // Descripción de la familia
          Text(
            widget.familia.descripcion,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colores.gris, fontSize: 15),
          ),
          const SizedBox(height: 12),
          // Las líneas de datos que he preparado arriba
          Column(children: lineas),
          const SizedBox(height: 4),
          // Enlace a la página oficial
          TextButton.icon(
            onPressed: abrirEnlace,
            icon: Icon(Icons.open_in_new, color: color),
            label: Text(
              'Ver la página oficial de esta versión',
              style: TextStyle(color: color),
            ),
          ),
          // Calificación guardada
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star, size: 30, color: color),
              Text(
                ' ${version.calificacion}/10',
                style: const TextStyle(fontSize: 24),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Una línea de datos: un icono y un texto al lado.
  Widget dato(IconData icono, String texto) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icono, size: 18, color: Colores.gris),
          const SizedBox(width: 6),
          // Flexible: si el texto es largo, baja de línea en vez de salirse
          Flexible(
            child: Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // PARTE 2: LA BARRA DE VERSIONES
  // La más antigua a la izquierda y la más nueva a la derecha.
  // ------------------------------------------------------------------

  Widget get barraVersiones {
    List<Version> versiones = widget.familia.versiones;

    // Con una sola versión no hace falta barra
    // (además, Flutter da error si divisions vale 0).
    if (versiones.length < 2) {
      return const SizedBox();
    }

    // Preparo los números que van debajo de la barra ("4.5", "5", "5.5"...).
    // El de la versión elegida va en color y en negrita.
    List<Widget> etiquetas = [];
    for (int i = 0; i < versiones.length; i++) {
      Color colorEtiqueta = Colores.gris;
      FontWeight grosor = FontWeight.normal;

      if (i == indiceVersion) {
        colorEtiqueta = Colores.principal;
        grosor = FontWeight.bold;
      }

      etiquetas.add(
        SizedBox(
          width: 40,
          child: Text(
            versiones[i].version,
            textAlign: TextAlign.center,
            style: TextStyle(color: colorEtiqueta, fontWeight: grosor),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8),
            child: Text('Versión', style: TextStyle(color: Colores.gris)),
          ),
          Slider(
            min: 0,
            max: (versiones.length - 1).toDouble(),
            divisions: versiones.length - 1, // una parada por versión
            value: indiceVersion.toDouble(),
            label: versionElegida().version,
            onChanged: cambiarVersion,
          ),
          // Los números debajo de cada parada de la barra
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: etiquetas,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // PARTE 3: LA BARRA DE CALIFICACIÓN (igual que en el ejemplo Digimon)
  // ------------------------------------------------------------------

  Widget get addYourRating {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              'Tu calificación para ${versionElegida().nombre}',
              style: const TextStyle(color: Colores.gris),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Slider(
                  min: 0,
                  max: 10,
                  divisions: 10,
                  value: sliderValue,
                  onChanged: (nuevaNota) {
                    setState(() {
                      sliderValue = nuevaNota;
                    });
                  },
                ),
              ),
              // El número de la nota al lado de la barra
              SizedBox(
                width: 50,
                child: Text(
                  '${sliderValue.toInt()}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 25),
                ),
              ),
            ],
          ),
          Center(
            child: ElevatedButton(
              onPressed: updateRating,
              child: const Text('Guardar'),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // PARTE 4: SOBRE EL MODELO
  // Los textos salen del JSON (el apartado "secciones" de cada familia).
  // ------------------------------------------------------------------

  Widget get sobreElModelo {
    Color color = colorDeFamilia(widget.familia.familia);

    // Voy añadiendo los textos a esta lista, uno debajo de otro
    List<Widget> partes = [];

    partes.add(
      Text(
        'Sobre Claude ${widget.familia.familia}',
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
    );
    partes.add(const SizedBox(height: 12));

    // Un título y un texto por cada sección del JSON
    for (Seccion seccion in widget.familia.secciones) {
      partes.add(apartado(seccion.titulo, seccion.texto, color));
    }

    // Al final explico qué significan los datos de arriba.
    // Estos textos son iguales para todas las familias,
    // por eso los pongo aquí y no en el JSON.
    partes.add(
      apartado(
        '¿Qué es el precio por MTok?',
        'Usar Claude se paga por tokens, que son trozos de palabra. '
            'MTok quiere decir un millón de tokens. El primer precio es lo que '
            'cuesta cada millón de tokens que le envías y el segundo, cada '
            'millón que escribe él. Escribir es más caro que leer.',
        color,
      ),
    );
    partes.add(
      apartado(
        '¿Qué es el contexto?',
        'Es lo que puede leer de una vez: tu mensaje, los documentos que '
            'le pases y toda la conversación.',
        color,
      ),
    );
    partes.add(
      apartado(
        '¿Qué es la salida máxima?',
        'Es lo más largo que puede escribir en una sola respuesta.',
        color,
      ),
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: partes,
      ),
    );
  }

  // Un apartado: el título en el color de la familia y el texto debajo.
  Widget apartado(String titulo, String texto, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(texto, style: const TextStyle(fontSize: 15, height: 1.4)),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // LA PANTALLA ENTERA
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colores.oscuro,
        foregroundColor: Colores.fondo,
        title: Text('Claude ${widget.familia.familia}'),
      ),
      // Center + ConstrainedBox: en el ordenador, el contenido no pasa
      // de 700 píxeles de ancho y queda centrado. En el móvil no cambia nada.
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          // ListView: todo en una columna que se puede desplazar
          child: ListView(
            children: [
              datosVersion,
              barraVersiones,
              addYourRating,
              sobreElModelo,
            ],
          ),
        ),
      ),
    );
  }
}
