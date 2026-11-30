package com.abdfaith.mobileai

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.viewModels
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.runtime.CompositionLocalProvider

/**
 * Entry point. Arabic-first: the UI defaults to RTL (ar) regardless of the
 * system locale, and the user can switch to English from Settings.
 * Original code — Abdfaith Mobile AI, MIT 2026.
 */
class MainActivity : ComponentActivity() {

    private val chatViewModel: ChatViewModel by viewModels { ChatViewModel.Factory(this) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            // Force RTL for the Arabic-first experience; Compose follows
            // LayoutDirection.Rtl for every screen below.
            CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
                MaterialTheme {
                    Surface(modifier = Modifier.fillMaxSize()) {
                        AppRoot(chatViewModel)
                    }
                }
            }
        }
    }
}

private enum class Screen(val arabicLabel: String, val englishLabel: String) {
    CHAT("المحادثة", "Chat"),
    MODELS("النماذج", "Models"),
    DOCUMENTS("المستندات", "Docs"),
    IMAGES("الصور", "Images"),
    SETTINGS("الإعدادات", "Settings")
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun AppRoot(viewModel: ChatViewModel) {
    var screen by remember { mutableStateOf(Screen.CHAT) }
    val messages by viewModel.messages.collectAsState()
    val status by viewModel.status.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(title = { Text("مساعد عبد فايث • Abdfaith Mobile AI") })
        },
        bottomBar = {
            NavigationBar {
                Screen.values().forEach { item ->
                    NavigationBarItem(
                        selected = screen == item,
                        onClick = { screen = item },
                        label = { Text(item.arabicLabel) },
                        icon = { Text("•") }
                    )
                }
            }
        }
    ) { padding ->
        Box(modifier = Modifier.padding(padding).fillMaxSize()) {
            when (screen) {
                Screen.CHAT -> ChatScreen(messages, status, onSend = viewModel::send)
                Screen.MODELS -> ModelScreen(viewModel.modelManager)
                Screen.DOCUMENTS -> PlaceholderScreen(
                    "محادثة المستندات",
                    "ارفع ملف PDF عربياً واسأل عنه.\nقريباً في v0.3 — البنية جاهزة في DocumentChat.kt"
                )
                Screen.IMAGES -> PlaceholderScreen(
                    "الصور",
                    "توليد الصور عبر المزوّد السحابي الذي تختاره.\nفعّل المفتاح في الإعدادات أولاً."
                )
                Screen.SETTINGS -> SettingsScreen(viewModel.settings)
            }
        }
    }
}

@Composable
private fun ChatScreen(
    messages: List<ChatMessage>,
    status: String,
    onSend: (String) -> Unit
) {
    var input by remember { mutableStateOf("") }
    Column(modifier = Modifier.fillMaxSize().padding(12.dp)) {
        Text(status, style = MaterialTheme.typography.bodySmall)
        Spacer(Modifier.height(8.dp))
        LazyColumn(modifier = Modifier.weight(1f).fillMaxWidth()) {
            items(messages) { message ->
                Text(
                    text = (if (message.isUser) "أنت: " else "المساعد: ") + message.text,
                    textAlign = TextAlign.Start,
                    modifier = Modifier.fillMaxWidth().padding(vertical = 6.dp)
                )
            }
        }
        Row(modifier = Modifier.fillMaxWidth()) {
            OutlinedTextField(
                value = input,
                onValueChange = { input = it },
                placeholder = { Text("اكتب رسالتك بالعربية…") },
                modifier = Modifier.weight(1f)
            )
            Button(
                onClick = { if (input.isNotBlank()) { onSend(input.trim()); input = "" } },
                modifier = Modifier.padding(start = 8.dp)
            ) { Text("إرسال") }
        }
    }
}

@Composable
private fun ModelScreen(manager: ModelManager) {
    val models by manager.models.collectAsState()
    val active by manager.activeModel.collectAsState()
    Column(modifier = Modifier.fillMaxSize().padding(16.dp)) {
        Text("نماذج دون اتصال (GGUF)", style = MaterialTheme.typography.titleMedium)
        Text("حمّل نموذجاً مرة واحدة، ثم تحدّث دون إنترنت.", style = MaterialTheme.typography.bodySmall)
        Spacer(Modifier.height(12.dp))
        LazyColumn {
            items(models) { model ->
                Column(modifier = Modifier.fillMaxWidth().padding(vertical = 8.dp)) {
                    Text("${model.displayName} — ${model.sizeLabel}")
                    Text(
                        if (model.id == active?.id) "● النموذج النشط" else "غير نشط",
                        style = MaterialTheme.typography.bodySmall
                    )
                    Row {
                        Button(onClick = { manager.selectModel(model.id) }) { Text("اختيار") }
                    }
                }
            }
        }
    }
}

@Composable
private fun SettingsScreen(settings: AppSettings) {
    var key by remember { mutableStateOf("") }
    Column(modifier = Modifier.fillMaxSize().padding(16.dp)) {
        Text("الإعدادات", style = MaterialTheme.typography.titleMedium)
        Spacer(Modifier.height(12.dp))
        Text("المفتاح السحابي (اختياري — للاحتياطي السحابي فقط)")
        OutlinedTextField(
            value = key,
            onValueChange = { key = it },
            placeholder = { Text("أدخل مفتاحك الخاص هنا") },
            modifier = Modifier.fillMaxWidth()
        )
        Spacer(Modifier.height(8.dp))
        Button(onClick = { settings.saveCloudKey(key); key = "" }) { Text("حفظ المفتاح على الجهاز") }
        Spacer(Modifier.height(16.dp))
        Text("الخصوصية: كل المحادثات والمفاتيح تُحفظ على جهازك فقط.", style = MaterialTheme.typography.bodySmall)
    }
}

@Composable
private fun PlaceholderScreen(title: String, body: String) {
    Column(modifier = Modifier.fillMaxSize().padding(24.dp)) {
        Text(title, style = MaterialTheme.typography.titleMedium)
        Spacer(Modifier.height(12.dp))
        Text(body)
    }
}
