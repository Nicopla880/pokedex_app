import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/core/error/exceptions.dart';
import 'package:pokedex_app/core/network/dio_client.dart';

class _MockDio extends Mock implements Dio;

void main() {
  late _MockDio dio;
  late DioClient client;
  final options = RequestOptions(path: '/pokemon');

  setUp(() {
    dio = _MockDio();
    client = DioClient(dio: dio);
  });

  void stubError(DioException e) {
    when(
      () => dio.get<Object?>(
        any(),
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenThrow(e);
  }

  test('devuelve el mapa de la respuesta', () async {
    when(
      () => dio.get<Object?>(
        any(),
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenAnswer(
      (_) async => Response<Object?>(
        data: {'ok': true},
        statusCode: 200,
        requestOptions: options,
      ),
    );
    expect(await client.get('/pokemon'), {'ok': true});
  });

  test('payload que no es un mapa lanza ServerException', () {
    when(
      () => dio.get<Object?>(
        any(),
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenAnswer(
      (_) async => Response<Object?>(
        data: 'texto',
        statusCode: 200,
        requestOptions: options,
      ),
    );
    expect(client.get('/pokemon'), throwsA(isA<ServerException>()));
  });

  for (final type in [
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  ]) {
    test('$type -> NetworkException', () {
      stubError(DioException(requestOptions: options, type: type));
      expect(client.get('/pokemon'), throwsA(isA<NetworkException>()));
    });
  }

  DioException badResponse(int status) => DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(requestOptions: options, statusCode: status),
  );

  test('404 -> NotFoundException', () {
    stubError(badResponse(404));
    expect(client.get('/pokemon'), throwsA(isA<NotFoundException>()));
  });

  test('500 -> ServerException con statusCode', () {
    stubError(badResponse(500));
    expect(
      client.get('/pokemon'),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'status', 500),
      ),
    );
  });
}
