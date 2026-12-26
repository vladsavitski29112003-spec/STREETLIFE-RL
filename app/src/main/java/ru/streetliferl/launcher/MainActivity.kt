package ru.streetliferl.launcher

import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.net.Uri
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast

class MainActivity : Activity() {
    private val serverAddress = "188.127.241.74"
    private val serverPort = 1302
    private val websiteUrl = "https://vladsavitski29112003-spec.github.io/STREETLIFE-RL/"
    private val ink = Color.rgb(22, 36, 59)
    private val blue = Color.rgb(39, 100, 231)
    private val muted = Color.rgb(111, 126, 149)
    private val page = Color.rgb(244, 247, 251)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = Color.WHITE
        window.navigationBarColor = page
        window.decorView.systemUiVisibility = View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR

        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(20), dp(24), dp(20), dp(28))
            setBackgroundColor(page)
        }

        content.addView(text("STREETLIFE RL", 27f, ink, true))
        content.addView(text("MTA ROLEPLAY  •  ANDROID LAUNCHER", 11f, muted, true).apply {
            letterSpacing = .08f
            setPadding(0, dp(4), 0, dp(22))
        })

        val hero = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(20), dp(24), dp(20), dp(22))
            background = rounded(Color.rgb(20, 39, 70), 22)
        }
        hero.addView(text("ТВОЯ ЖИЗНЬ. ТВОИ ПРАВИЛА.", 23f, Color.WHITE, true))
        hero.addView(text("Добро пожаловать в STREETLIFE RL. Создай свою историю в мире RolePlay.", 14f, Color.rgb(220, 231, 250), false).apply {
            setPadding(0, dp(10), 0, dp(4))
        })
        content.addView(hero, matchWrap())

        content.addView(section("ИГРОВОЙ СЕРВЕР"))
        val server = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(18), dp(17), dp(18), dp(17))
            background = rounded(Color.WHITE, 18)
        }
        server.addView(text("STREETLIFE RL • MTA 1.6", 17f, ink, true))
        server.addView(text("$serverAddress:$serverPort", 16f, blue, true).apply {
            setPadding(0, dp(9), 0, dp(3))
        })
        server.addView(text("Игровой порт: $serverPort", 13f, muted, false))
        content.addView(server, matchWrap())

        val play = Button(this).apply {
            text = "ИГРАТЬ"
            textSize = 16f
            isAllCaps = false
            setTextColor(Color.WHITE)
            background = rounded(blue, 14)
            setOnClickListener { openMtaServer() }
        }
        content.addView(play, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, dp(54)
        ).apply { topMargin = dp(16) })

        val copy = Button(this).apply {
            text = "Скопировать IP сервера"
            textSize = 14f
            isAllCaps = false
            setTextColor(blue)
            background = rounded(Color.rgb(231, 239, 255), 14)
            setOnClickListener { copyServerAddress() }
        }
        content.addView(copy, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, dp(50)
        ).apply { topMargin = dp(9) })

        content.addView(section("ИНФОРМАЦИЯ"))
        val info = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(17), dp(16), dp(17), dp(16))
            background = rounded(Color.WHITE, 18)
        }
        info.addView(text("Перед подключением", 16f, ink, true))
        info.addView(text(
            "Для игры необходим совместимый MTA-клиент Android, который поддерживает ссылку mtasa://. Этот лаунчер открывает адрес сервера и не содержит игровой клиент.",
            13f, muted, false
        ).apply { setPadding(0, dp(7), 0, 0) })
        content.addView(info, matchWrap())

        val site = Button(this).apply {
            text = "САЙТ ПРОЕКТА"
            textSize = 14f
            isAllCaps = false
            setTextColor(ink)
            background = rounded(Color.WHITE, 14)
            setOnClickListener { openWebsite() }
        }
        content.addView(site, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, dp(50)
        ).apply { topMargin = dp(15) })

        content.addView(text("STREETLIFE RL  •  Версия 1.1", 11f, muted, false).apply {
            gravity = Gravity.CENTER
            setPadding(0, dp(22), 0, 0)
        })

        val scroll = ScrollView(this).apply {
            isFillViewport = true
            setBackgroundColor(page)
            addView(content)
        }
        setContentView(scroll)
    }

    private fun openMtaServer() {
        val uri = Uri.parse("mtasa://$serverAddress:$serverPort")
        val intent = Intent(Intent.ACTION_VIEW, uri)
        try {
            startActivity(intent)
        } catch (_: Exception) {
            Toast.makeText(
                this,
                "Не найден совместимый MTA-клиент Android. Установи клиент с поддержкой mtasa://.",
                Toast.LENGTH_LONG
            ).show()
        }
    }

    private fun copyServerAddress() {
        val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        clipboard.setPrimaryClip(ClipData.newPlainText("STREETLIFE RL server", "$serverAddress:$serverPort"))
        Toast.makeText(this, "Адрес сервера скопирован", Toast.LENGTH_SHORT).show()
    }

    private fun openWebsite() {
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(websiteUrl)))
        } catch (_: Exception) {
            Toast.makeText(this, "Не удалось открыть сайт", Toast.LENGTH_SHORT).show()
        }
    }

    private fun section(value: String) = text(value, 11f, muted, true).apply {
        setPadding(dp(2), dp(22), 0, dp(9))
        letterSpacing = .1f
    }

    private fun text(value: String, size: Float, color: Int, bold: Boolean) =
        TextView(this).apply {
            text = value
            textSize = size
            setTextColor(color)
            if (bold) typeface = Typeface.DEFAULT_BOLD
        }

    private fun rounded(color: Int, radius: Int) = GradientDrawable().apply {
        setColor(color)
        cornerRadius = dp(radius).toFloat()
    }

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()

    private fun matchWrap() = LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT
    )
}