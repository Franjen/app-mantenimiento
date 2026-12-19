import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/theme/spacing.dart';
import '../../state/categorias_provider.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../molecules/app_snack_bar.dart';
import '../organisms/estado_view.dart';

/// Crear (id == null) o editar una categoría. Guarda de verdad: llama al
/// provider, que usa el repositorio (la API con Dio, o datos falsos).
class CategoriaFormPage extends StatefulWidget {
  const CategoriaFormPage({super.key, this.id});

  final int? id;

  @override
  State<CategoriaFormPage> createState() => _CategoriaFormPageState();
}

class _CategoriaFormPageState extends State<CategoriaFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _descripcion;
  late final bool _noExiste;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final categoria = context.read<CategoriasProvider>().porId(widget.id);
    _noExiste = widget.id != null && categoria == null;
    _nombre = TextEditingController(text: categoria?.nombre);
    _descripcion = TextEditingController(text: categoria?.descripcion);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  // Mismas reglas que la API (CreateCategoriaDto): nombre obligatorio y
  // hasta 80 caracteres; descripción opcional, hasta 255.
  String? _validarNombre(String? v) {
    if (v == null || v.trim().isEmpty) return 'Este campo es obligatorio';
    if (v.trim().length > 80) return 'Máximo 80 caracteres';
    return null;
  }

  String? _validarDescripcion(String? v) =>
      (v != null && v.trim().length > 255) ? 'Máximo 255 caracteres' : null;

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    final categorias = context.read<CategoriasProvider>();
    try {
      if (widget.id == null) {
        await categorias.crear(
          nombre: _nombre.text,
          descripcion: _descripcion.text,
        );
      } else {
        await categorias.actualizar(
          widget.id!,
          nombre: _nombre.text,
          descripcion: _descripcion.text,
        );
      }
      if (!mounted) return;
      showAppSnackBar(context, 'Categoría guardada');
      context.pop();
    } on AppException catch (e) {
      if (!mounted) return;
      setState(
        () => _guardando = false,
      ); // el usuario puede corregir y reintentar
      showAppSnackBar(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_noExiste) {
      return Scaffold(
        appBar: AppBar(title: const Text('Editar categoría')),
        body: const EstadoView(
          icon: Icons.search_off,
          title: 'Categoría no encontrada',
          message: 'Puede que haya sido eliminada.',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.id == null ? 'Nueva categoría' : 'Editar categoría'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(Spacing.lg),
          children: [
            Column(
              spacing: Spacing.lg,
              children: [
                AppTextField(
                  label: 'Nombre',
                  controller: _nombre,
                  validator: _validarNombre,
                  textInputAction: TextInputAction.next,
                ),
                AppTextField(
                  label: 'Descripción',
                  controller: _descripcion,
                  validator: _validarDescripcion,
                ),
                const SizedBox(height: Spacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: _guardando ? 'Guardando…' : 'Guardar',
                    // onPressed: null deshabilita el botón: evita el doble toque.
                    onPressed: _guardando ? null : _guardar,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
