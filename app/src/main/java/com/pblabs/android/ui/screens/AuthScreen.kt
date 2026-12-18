package com.pblabs.android.ui.screens

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Email
import androidx.compose.material.icons.outlined.Lock
import androidx.compose.material.icons.outlined.Person
import androidx.compose.material.icons.outlined.Visibility
import androidx.compose.material.icons.outlined.VisibilityOff
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.PrimaryTabRow
import androidx.compose.material3.Surface
import androidx.compose.material3.Tab
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.unit.dp
import com.pblabs.android.R
import com.pblabs.android.ui.components.PblabsBrandLogo

const val ROUTE_AUTH = "auth"

enum class AuthMode {
  LOGIN,
  REGISTER,
}

/**
 * Halaman Login/Register Native (salah satu dari empat UI baru yang disetujui).
 * Mendukung layar landscape handheld dan tablet secara responsif.
 */
@Composable
fun AuthScreen(
  isLoading: Boolean,
  errorMessage: String?,
  configMissing: Boolean,
  onLogin: (username: String, password: String) -> Unit,
  onRegister: (username: String, password: String, email: String) -> Unit,
  modifier: Modifier = Modifier,
) {
  var mode by remember { mutableStateOf(AuthMode.LOGIN) }
  var username by remember { mutableStateOf("") }
  var password by remember { mutableStateOf("") }
  var email by remember { mutableStateOf("") }
  var showPassword by remember { mutableStateOf(false) }

  val submit = {
    if (mode == AuthMode.LOGIN) {
      onLogin(username, password)
    } else {
      onRegister(username, password, email)
    }
  }

  BoxWithConstraints(
    modifier =
      modifier
        .fillMaxSize()
        .background(MaterialTheme.colorScheme.background)
        .padding(horizontal = 24.dp, vertical = 16.dp)
        .testTag("auth_screen"),
    contentAlignment = Alignment.Center,
  ) {
    val wide = maxWidth >= 640.dp
    if (wide) {
      Row(
        modifier = Modifier.widthIn(max = 880.dp).fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(32.dp),
      ) {
        Box(
          modifier = Modifier.weight(0.42f),
          contentAlignment = Alignment.Center,
        ) {
          PblabsBrandLogo(size = 188.dp)
        }
        AuthFormCard(
          mode = mode,
          username = username,
          password = password,
          email = email,
          showPassword = showPassword,
          isLoading = isLoading,
          errorMessage = errorMessage,
          configMissing = configMissing,
          onModeChange = { mode = it },
          onUsernameChange = { username = it },
          onPasswordChange = { password = it },
          onEmailChange = { email = it },
          onTogglePassword = { showPassword = !showPassword },
          onSubmit = submit,
          scrollCardContent = true,
          modifier = Modifier.weight(0.58f),
        )
      }
    } else {
      Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center,
      ) {
        PblabsBrandLogo(size = 112.dp)
        Spacer(modifier = Modifier.height(16.dp))
        AuthFormCard(
          mode = mode,
          username = username,
          password = password,
          email = email,
          showPassword = showPassword,
          isLoading = isLoading,
          errorMessage = errorMessage,
          configMissing = configMissing,
          onModeChange = { mode = it },
          onUsernameChange = { username = it },
          onPasswordChange = { password = it },
          onEmailChange = { email = it },
          onTogglePassword = { showPassword = !showPassword },
          onSubmit = submit,
          scrollCardContent = false,
          modifier = Modifier.widthIn(max = 460.dp).fillMaxWidth(),
        )
      }
    }
  }
}

@Composable
private fun AuthFormCard(
  mode: AuthMode,
  username: String,
  password: String,
  email: String,
  showPassword: Boolean,
  isLoading: Boolean,
  errorMessage: String?,
  configMissing: Boolean,
  onModeChange: (AuthMode) -> Unit,
  onUsernameChange: (String) -> Unit,
  onPasswordChange: (String) -> Unit,
  onEmailChange: (String) -> Unit,
  onTogglePassword: () -> Unit,
  onSubmit: () -> Unit,
  scrollCardContent: Boolean,
  modifier: Modifier = Modifier,
) {
  Surface(
    modifier = modifier,
    color = MaterialTheme.colorScheme.surface,
    shape = MaterialTheme.shapes.large,
    border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
    tonalElevation = 2.dp,
  ) {
    val contentModifier =
      if (scrollCardContent) {
        Modifier.padding(20.dp).verticalScroll(rememberScrollState())
      } else {
        Modifier.padding(20.dp)
      }
    Column(
      modifier = contentModifier,
      verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
      PrimaryTabRow(
        selectedTabIndex = mode.ordinal,
        containerColor = MaterialTheme.colorScheme.surface,
      ) {
        Tab(
          selected = mode == AuthMode.LOGIN,
          onClick = { onModeChange(AuthMode.LOGIN) },
          modifier = Modifier.heightIn(min = 48.dp).testTag("auth_tab_login"),
          text = { Text(text = stringResource(R.string.auth_tab_login)) },
        )
        Tab(
          selected = mode == AuthMode.REGISTER,
          onClick = { onModeChange(AuthMode.REGISTER) },
          modifier = Modifier.heightIn(min = 48.dp).testTag("auth_tab_register"),
          text = { Text(text = stringResource(R.string.auth_tab_register)) },
        )
      }

      if (configMissing) {
        Surface(
          color = MaterialTheme.colorScheme.error.copy(alpha = 0.14f),
          shape = MaterialTheme.shapes.small,
        ) {
          Text(
            text = stringResource(R.string.auth_config_missing),
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.error,
            modifier = Modifier.fillMaxWidth().padding(12.dp),
          )
        }
      }

      OutlinedTextField(
        value = username,
        onValueChange = onUsernameChange,
        singleLine = true,
        enabled = !isLoading,
        label = { Text(stringResource(R.string.auth_username_label)) },
        leadingIcon = { Icon(Icons.Outlined.Person, contentDescription = null) },
        keyboardOptions = KeyboardOptions(imeAction = ImeAction.Next),
        modifier = Modifier.fillMaxWidth().testTag("auth_username_input"),
      )

      OutlinedTextField(
        value = password,
        onValueChange = onPasswordChange,
        singleLine = true,
        enabled = !isLoading,
        label = { Text(stringResource(R.string.auth_password_label)) },
        leadingIcon = { Icon(Icons.Outlined.Lock, contentDescription = null) },
        trailingIcon = {
          IconButton(
            onClick = onTogglePassword,
            modifier = Modifier.testTag("auth_password_toggle"),
          ) {
            Icon(
              imageVector = if (showPassword) Icons.Outlined.VisibilityOff else Icons.Outlined.Visibility,
              contentDescription =
                stringResource(
                  if (showPassword) R.string.auth_toggle_password_hide else R.string.auth_toggle_password_show,
                ),
            )
          }
        },
        visualTransformation = if (showPassword) VisualTransformation.None else PasswordVisualTransformation(),
        keyboardOptions =
          KeyboardOptions(
            keyboardType = KeyboardType.Password,
            imeAction = if (mode == AuthMode.LOGIN) ImeAction.Done else ImeAction.Next,
          ),
        keyboardActions =
          KeyboardActions(
            onDone = { if (mode == AuthMode.LOGIN && !isLoading) onSubmit() },
          ),
        modifier = Modifier.fillMaxWidth().testTag("auth_password_input"),
      )

      AnimatedVisibility(visible = mode == AuthMode.REGISTER) {
        OutlinedTextField(
          value = email,
          onValueChange = onEmailChange,
          singleLine = true,
          enabled = !isLoading,
          label = { Text(stringResource(R.string.auth_email_label)) },
          leadingIcon = { Icon(Icons.Outlined.Email, contentDescription = null) },
          keyboardOptions =
            KeyboardOptions(
              keyboardType = KeyboardType.Email,
              imeAction = ImeAction.Done,
            ),
          keyboardActions =
            KeyboardActions(
              onDone = { if (!isLoading) onSubmit() },
            ),
          modifier = Modifier.fillMaxWidth().testTag("auth_email_input"),
        )
      }

      if (!errorMessage.isNullOrBlank()) {
        Text(
          text = errorMessage,
          style = MaterialTheme.typography.bodyMedium,
          color = MaterialTheme.colorScheme.error,
          modifier = Modifier.fillMaxWidth().testTag("auth_error_text"),
        )
      }

      Button(
        onClick = onSubmit,
        enabled = !isLoading,
        modifier = Modifier.fillMaxWidth().heightIn(min = 52.dp).testTag("auth_submit_button"),
      ) {
        if (isLoading) {
          CircularProgressIndicator(
            modifier = Modifier.size(18.dp),
            strokeWidth = 2.dp,
            color = MaterialTheme.colorScheme.onPrimary,
          )
          Spacer(modifier = Modifier.width(10.dp))
          Text(text = stringResource(R.string.auth_submitting))
        } else {
          Text(
            text =
              stringResource(
                if (mode == AuthMode.LOGIN) R.string.auth_submit_login else R.string.auth_submit_register,
              ),
          )
        }
      }
    }
  }
}
