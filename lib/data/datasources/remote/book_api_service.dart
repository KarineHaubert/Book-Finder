
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:book_finder/core/constants/app_constants.dart';

part 'book_api_service.g.dart';

@RestApi(baseUrl: AppConstants.googleBooksBaseUrl)
abstract class BookApiService {
  factory BookApiService(Dio dio, {String baseUrl}) = _BookApiService;

  @GET("volumes")
@DioResponseType(ResponseType.plain)
Future<String> searchBooks(
  @Query("q") String query, {
  @Query("maxResults") int maxResults = 20,
  @Query("startIndex") int startIndex = 0,
  @Query("printType") String printType = "books",
});

  @GET("volumes/{id}")
@DioResponseType(ResponseType.plain)
Future<String> getBookById(@Path("id") String volumeId);

  @GET("volumes")
@DioResponseType(ResponseType.plain)
Future<String> getPopularBooks({
    @Query("q") String query = "programming",
    @Query("orderBy") String orderBy = "relevance",
    @Query("maxResults") int maxResults = 10,
    @Query("printType") String printType = "books",
  });

  @GET("volumes")
@DioResponseType(ResponseType.plain)
Future<String> getNewestBooks({
    @Query("q") String query = "technology",
    @Query("orderBy") String orderBy = "newest",
    @Query("maxResults") int maxResults = 10,
    @Query("printType") String printType = "books",
  });
}