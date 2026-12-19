import 'dart:convert';
import 'dart:io';

import 'package:app_mantenimiento/core/errors/app_exception.dart';
import 'package:app_mantenimiento/core/network/api_client.dart';
import 'package:app_mantenimiento/data/repositories/categorias_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Servidor HTTP de verdad (en tu computador, puerto libre) que imita la API.
/// Así se prueba Dio completo —cabeceras, JSON, códigos y errores— sin
/// depender de internet ni de la base de datos.
class ApiFalsa {
  late final HttpServer _server;
  final recibidas =
      <({String metodo, String ruta, String? auth, String cuerpo})>[];

  /// Lo que responde el servidor; cada prueba lo cambia.
  Future<void> Function(HttpRequest r, String cuerpo) responder = (
    r,
    _,
  ) async => json(r, 404, {'statusCode': 404, 'message': 'Sin ruta'});

  String get url => 'http://127.0.0.1:${_server.port}';

  Future<void> iniciar() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((r) async {
      final cuerpo = await utf8.decoder.bind(r).join();
      recibidas.add((
        metodo: r.method,
        ruta: r.uri.path,
        auth: r.headers.value('authorization'),
        cuerpo: cuerpo,
      ));
      await responder(r, cuerpo);
      await r.response.close();
    });
  }

  Future<void> cerrar() => _server.close(force: true);
}

Future<void> json(HttpRequest r, int status, Object cuerpo) async {
  r.response
    ..statusCode = status
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(cuerpo));
}

void main() {
  late ApiFalsa api;
  late ApiCategoriasRepository repo;

  setUp(() async {
    api = ApiFalsa();
    await api.iniciar();
    repo = ApiCategoriasRepository(
      crearDio(baseUrl: api.url, token: 'token-de-prueba'),
    );
  });
  tearDown(() => api.cerrar());

  test('listar lee el arreglo JSON y envía el token en la cabecera', () async {
    api.responder = (r, _) => json(r, 200, [
      {'id': 1, 'nombre': 'Neumática', 'descripcion': 'Aire'},
      {'id': 2, 'nombre': 'Eléctrica', 'descripcion': null},
    ]);

    final categorias = await repo.listar();

    expect(categorias.map((c) => c.nombre), ['Neumática', 'Eléctrica']);
    expect(categorias[1].descripcion, isNull);
    expect(api.recibidas.single.metodo, 'GET');
    expect(api.recibidas.single.ruta, '/categorias');
    expect(api.recibidas.single.auth, 'Bearer token-de-prueba');
  });

  test(
    'crear envía el cuerpo JSON (sin espacios sobrantes) y lee la respuesta',
    () async {
      api.responder = (r, _) =>
          json(r, 201, {'id': 7, 'nombre': 'Plomería', 'descripcion': 'Tubos'});

      final c = await repo.crear(nombre: '  Plomería ', descripcion: 'Tubos');

      expect(c.id, 7);
      final p = api.recibidas.single;
      expect(p.metodo, 'POST');
      expect(jsonDecode(p.cuerpo), {
        'nombre': 'Plomería',
        'descripcion': 'Tubos',
      });
    },
  );

  test('actualizar usa PATCH sobre /categorias/:id', () async {
    api.responder = (r, _) =>
        json(r, 200, {'id': 7, 'nombre': 'Plomería 2', 'descripcion': ''});

    await repo.actualizar(7, nombre: 'Plomería 2');

    expect(api.recibidas.single.metodo, 'PATCH');
    expect(api.recibidas.single.ruta, '/categorias/7');
  });

  test('eliminar usa DELETE sobre /categorias/:id', () async {
    api.responder = (r, _) => json(r, 200, {'id': 7, 'nombre': 'x'});

    await repo.eliminar(7);

    expect(api.recibidas.single.metodo, 'DELETE');
    expect(api.recibidas.single.ruta, '/categorias/7');
  });

  test('409 llega como AppException con el mensaje de la API', () async {
    api.responder = (r, _) => json(r, 409, {
      'statusCode': 409,
      'message': 'Operación no permitida: hay registros relacionados',
    });

    await expectLater(
      repo.eliminar(1),
      throwsA(
        isA<AppException>()
            .having((e) => e.statusCode, 'statusCode', 409)
            .having((e) => e.message, 'message', contains('no permitida')),
      ),
    );
  });

  test('400 de validación une la lista de mensajes', () async {
    api.responder = (r, _) => json(r, 400, {
      'statusCode': 400,
      'message': ['nombre should not be empty', 'nombre must be a string'],
      'error': 'Bad Request',
    });

    await expectLater(
      repo.crear(nombre: ''),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'message',
          'nombre should not be empty. nombre must be a string',
        ),
      ),
    );
  });

  test('401, 403, 404 y 500 tienen su mensaje', () async {
    Future<String> mensajeCon(int status, Object cuerpo) async {
      api.responder = (r, _) => json(r, status, cuerpo);
      try {
        await repo.listar();
      } on AppException catch (e) {
        return e.message;
      }
      return 'sin error';
    }

    expect(
      await mensajeCon(401, {'message': 'Unauthorized'}),
      'Tu sesión venció. Inicia sesión de nuevo.',
    );
    expect(
      await mensajeCon(403, {'message': 'Forbidden resource'}),
      'No tienes permiso para hacer esto.',
    );
    expect(
      await mensajeCon(404, {'message': 'La categoría 9 no existe'}),
      'La categoría 9 no existe',
    );
    expect(
      await mensajeCon(500, {'message': 'Error de base de datos'}),
      'El servidor tuvo un problema. Inténtalo más tarde.',
    );
  });

  test('sin token no se envía la cabecera Authorization', () async {
    api.responder = (r, _) => json(r, 200, <Object>[]);
    final sinToken = ApiCategoriasRepository(
      crearDio(baseUrl: api.url, token: ''),
    );

    await sinToken.listar();

    expect(api.recibidas.single.auth, isNull);
  });

  test('un servidor apagado da un mensaje de conexión', () async {
    final url = api.url;
    await api.cerrar(); // el puerto queda cerrado
    final repoSinServidor = ApiCategoriasRepository(
      crearDio(baseUrl: url, token: 't'),
    );

    await expectLater(
      repoSinServidor.listar(),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'message',
          'No pudimos conectar con el servidor. Revisa tu conexión.',
        ),
      ),
    );
    // tearDown vuelve a cerrar: es seguro.
  });

  test('si el servidor tarda más que el tiempo de espera, avisa', () async {
    api.responder = (r, _) async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await json(r, 200, <Object>[]);
    };
    final impaciente = ApiCategoriasRepository(
      crearDio(
        baseUrl: api.url,
        token: 't',
        receiveTimeout: const Duration(milliseconds: 150),
      ),
    );

    await expectLater(
      impaciente.listar(),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'message',
          contains('tardó demasiado'),
        ),
      ),
    );
  });
}
