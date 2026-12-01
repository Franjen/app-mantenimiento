import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/spacing.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/equipo.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../molecules/app_snack_bar.dart';

/// Crear (id == null) o editar un equipo. En el prototipo solo valida
/// y muestra el mensaje; guardar de verdad llega con la API (clase 5).
class EquipoFormPage extends StatefulWidget {
  const EquipoFormPage({super.key, this.id});

  final int? id;

  @override
  State<EquipoFormPage> createState() => _EquipoFormPageState();
}

class _EquipoFormPageState extends State<EquipoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _codigo = TextEditingController(text: _equipo?.codigo);
  late final _nombre = TextEditingController(text: _equipo?.nombre);
  late final _marca = TextEditingController(text: _equipo?.marca);
  late final _ubicacion = TextEditingController(text: _equipo?.ubicacion);
  late int? _categoriaId = _equipo?.categoria.id;

  Equipo? get _equipo => equipoPorId(widget.id);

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
    final editando = widget.id != null;
    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar equipo' : 'Nuevo equipo')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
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
                  initialValue: _categoriaId,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: [
                    for (final c in categoriasMock)
                      DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                  ],
                  validator: (v) =>
                      v == null ? 'Selecciona una categoría' : null,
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
