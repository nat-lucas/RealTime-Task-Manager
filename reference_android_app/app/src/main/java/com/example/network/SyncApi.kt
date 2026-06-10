package com.example.network

import com.example.model.Task
import okhttp3.OkHttpClient
import okhttp3.ResponseBody
import okhttp3.logging.HttpLoggingInterceptor
import retrofit2.Response
import retrofit2.Retrofit
import retrofit2.converter.moshi.MoshiConverterFactory
import retrofit2.http.Body
import retrofit2.http.GET
import retrofit2.http.Headers
import retrofit2.http.PUT
import retrofit2.http.Path
import java.util.concurrent.TimeUnit

interface SyncApi {
    @GET("{roomCode}_tasks")
    suspend fun getTasks(@Path("roomCode") roomCode: String): Response<List<Task>>

    @Headers("Content-Type: application/json")
    @PUT("{roomCode}_tasks")
    suspend fun saveTasks(@Path("roomCode") roomCode: String, @Body tasks: List<Task>): Response<ResponseBody>
}

object RetrofitInstance {
    // Unique isolated bucket ID for this App to avoid any overlap
    private const val BASE_URL = "https://kvdb.io/t_sync_qzvwpx/"

    private val loggingInterceptor = HttpLoggingInterceptor().apply {
        level = HttpLoggingInterceptor.Level.BODY
    }

    private val okHttpClient = OkHttpClient.Builder()
        .addInterceptor(loggingInterceptor)
        .connectTimeout(15, TimeUnit.SECONDS)
        .readTimeout(15, TimeUnit.SECONDS)
        .writeTimeout(15, TimeUnit.SECONDS)
        .build()

    val api: SyncApi by lazy {
        Retrofit.Builder()
            .baseUrl(BASE_URL)
            .client(okHttpClient)
            .addConverterFactory(MoshiConverterFactory.create())
            .build()
            .create(SyncApi::class.java)
    }
}
