package com.pblabs.android.network

import kotlinx.coroutines.runBlocking
import okhttp3.OkHttpClient
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@RunWith(RobolectricTestRunner::class)
class Phase3AuthRepositoryTest {
  private lateinit var server: MockWebServer
  private lateinit var repository: Phase3AuthRepository

  @Before fun setUp() {
    server = MockWebServer()
    server.start()
    repository = Phase3AuthRepository(
      callFactory = OkHttpClient(),
      allowLoopbackHttpForTest = true,
      clockMs = { 1234L },
    )
  }

  @After fun tearDown() {
    server.shutdown()
  }

  private fun tokensJson() = """{
    "accountId":"11111111-1111-4111-8111-111111111111",
    "username":"tester",
    "sessionId":"22222222-2222-4222-8222-222222222222",
    "accessToken":"access-secret",
    "accessExpiresIn":300,
    "refreshToken":"refresh-secret",
    "refreshExpiresAt":"2027-01-01T00:00:00.000Z"
  }"""

  @Test fun loginUsesPhase3RouteAndParsesRotatingTokens() = runBlocking {
    server.enqueue(MockResponse().setResponseCode(200).setBody(tokensJson()))
    val result = repository.login(server.url("/").toString(), "tester", "password")
    assertEquals("tester", result.username)
    assertEquals("access-secret", result.accessToken)
    assertEquals("refresh-secret", result.refreshToken)
    assertEquals(1234L, result.receivedAtEpochMs)
    val request = server.takeRequest()
    assertEquals("/v1/auth/login", request.path)
    assertEquals("tester", request.body.readUtf8().let { org.json.JSONObject(it).optString("username") })
  }

  @Test fun refreshSendsRefreshTokenAndReadsRotatedCredentials() = runBlocking {
    server.enqueue(MockResponse().setResponseCode(200).setBody(tokensJson().replace("refresh-secret", "rotated-secret")))
    val result = repository.refresh(server.url("/").toString(), "old-refresh")
    assertEquals("rotated-secret", result.refreshToken)
    val request = server.takeRequest()
    assertEquals("/v1/auth/refresh", request.path)
    assertEquals("old-refresh", org.json.JSONObject(request.body.readUtf8()).optString("refreshToken"))
  }

  @Test fun gameTicketUsesBearerAndReturnsSingleUseTicket() = runBlocking {
    server.enqueue(MockResponse().setResponseCode(201).setBody("""{"ticket":"one-time-ticket","expiresIn":30}"""))
    val ticket = repository.requestGameTicket(server.url("/").toString(), "access-secret")
    assertEquals("one-time-ticket", ticket.value)
    assertEquals("Bearer access-secret", server.takeRequest().getHeader("Authorization"))
  }

  @Test fun loginMapsServerErrorsWithoutLeakingBody() = runBlocking {
    server.enqueue(MockResponse().setResponseCode(401).setBody("""{"error":"unauthorized"}"""))
    val error = assertThrows(Phase3AuthException::class.java) {
      runBlocking { repository.login(server.url("/").toString(), "tester", "wrong") }
    }
    assertEquals(401, error.statusCode)
    assertEquals("unauthorized", error.errorCode)
    assertEquals(false, error.message?.contains("wrong") == true)
  }
}
