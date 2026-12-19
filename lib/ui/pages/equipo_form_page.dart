import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../state/categorias_provider.dart';
import '../../state/equipos_provider.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../molecules/app_snack_bar.dart';

/// Crear (id == null) o editar un equipo. Por ahora solo valida y muestra
/// el mensaje; guardar de verdad llega con la API (clase 5).
class EquipoFormPage extends StatefulWidget {
  const EquipoFormPage({super.key, this.id});

  final int? id;

  @override
  State<EquipoFormPage> createState() => _EquipoFormPageState();
}

class _EquipoFormPageState extends State<EquipoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codigo;
  late final TextEditingController _nombre;
  late final TextEditingController _marca;
  late final TextEditingController _ubicacion;
  int? _categoriaId;

  @override
  void initState() {
    super.initState();
    // `read` (no `watch`) porque solo necesitamos el valor inicial.
    final equipo = context.read<EquiposProvider>().porId(widget.id);
    _codigo = TextEditingController(text: equipo?.codigo);
    _nombre = TextEditingController(text: equipo?.nombre);
    _marca = TextEditingController(text: equipo?.marca);
    _ubicacion = TextEditingController(text: equipo?.ubicacion);
    _categoriaId = equipo?.categoria.id;
  }

  @override
  void dispose() {
    _codigo.dispose();
    _nombre.dispose();
    _marca.dispose();
    _ubicacion.dispose();
    super.dispose();
  }

  String? _requerido(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Este campo es obligatorio' : null;

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    showAppSnackBar(context, 'Equipo guardado (demo)');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final categorias = context.watch<CategoriasProvider>().items;
    final editando = widget.id != null;
    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar equipo' : 'Nuevo equipo')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(Spacing.lg),
          children: [
            Column(
              spacing: Spacing.lg,
              children: [
                AppTextField(
                  label: 'Código',
                  controller: _codigo,
                  validator: _requerido,
                  textInputAction: TextInputAction.next,
                ),
                AppTextField(
                  label: 'Nombre del equipo',
                  controller: _nombre,
                  validator: _requerido,
                  textInputAction: TextInputAction.next,
                ),
                AppTextField(label: 'Marca', controller: _marca),
                AppTextField(label: 'Ubicación', controller: _ubicacion),
                DropdownButtonFormField<int>(
                  // El valor debe existir en la lista, o Flutter lanza error.
                  initialValue: categorias.any((c) => c.id == _categoriaId)
                      ? _categoriaId
                      : null,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: [
                    for (final c in categorias)
                      DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                  ],
                  validator: (v) => v == null ? 'Selecciona una categoría' : null,
                  onChanged: (v) => setState(() => _categoriaId = v),
                ),
                const SizedBox(height: Spacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(label: 'Guardar', onPressed: _guardar),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
