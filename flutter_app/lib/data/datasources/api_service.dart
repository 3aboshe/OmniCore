import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:3001/api')
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  static ApiService create() {
    final dio = Dio();
    dio.interceptors.add(PrettyDioLogger());
    return ApiService(dio);
  }

  @POST('/auth/login')
  Future<Map<String, dynamic>> login(
    @Field('email') String email,
    @Field('password') String password,
  );

  @POST('/auth/register')
  Future<Map<String, dynamic>> register(
    @Body() Map<String, dynamic> data,
  );

  @GET('/inventory/products')
  Future<Map<String, dynamic>> getProducts();

  @POST('/inventory/products')
  Future<Map<String, dynamic>> createProduct(
    @Body() Map<String, dynamic> data,
  );
}
