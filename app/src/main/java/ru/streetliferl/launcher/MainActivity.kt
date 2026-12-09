package ru.streetliferl.launcher

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.net.Uri
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast

class MainActivity : Activity() {
    private val serverAddress = "188.127.241.74"
    private val serverPort = 1302

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(28, 48, 28, 28)
            setBackgroundColor(Color.rgb(245, 247, 250))
        }

        val title = TextView(this).apply {
            text = "STREETLIFE RL"
            textSize = 30f
            setTextColor(Color.rgb(25, 35, 55))
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
        }
        root.addView(title, matchWrap())

        val subtitle = TextView(this).apply {
            text = "MTA ROLEPLAY • ANDROID LAUNCHER"
            textSize = 12f
            setTextColor(Color.DKGRAY)
            gravity = Gravity.CENTER
            setPadding(0, 8, 0, 32)
        }
        root.addView(subtitle, matchWrap())

        val serverCard = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(20, 20, 20, 20)
            setBackgroundColor(Color.WHITE)
        }
        val serverTitle = TextView(this).apply {
            text = "Игровой сервер"
            textSize = 20f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.rgb(25, 35, 55))
        }
        serverCard.addView(serverTitle, matchWrap())
        val details = TextView(this).apply {
            text = "$serverAddress:$serverPort\nВерсия клиента: MTA 1.6"
            textSize = 16f
            setTextColor(Color.DKGRAY)
            setPadding(0, 12, 0, 4)
        }
        serverCard.addView(details, matchWrap())
        root.addView(serverCard, matchWrap())

        val play = Button(this).apply {
            text = "ИГРАТЬ"
            textSize = 18f
            setOnClickListener { openMtaServer() }
        }
        val playParams = LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.WRAP_CONTENT
        ).apply { topMargin = 28 }
        root.addView(play, playParams)

        val info = TextView(this).apply {
            text = "Лаунчер открывает адрес сервера через установленный MTA-клиент. Если клиент не установлен или не поддерживает ссылку mtasa://, подключение не начнётся."
            textSize = 13f
            setTextColor(Color.GRAY)
            setPadding(0, 24, 0, 0)
        }
        root.addView(info, matchWrap())

        val footer = TextView(this).apply {
            text = "STREETLIFE RL • Версия 1.0"
            textSize = 12f
            setTextColor(Color.GRAY)
            gravity = Gravity.CENTER
            setPadding(0, 36, 0, 0)
        }
        root.addView(footer, matchWrap())
        setContentView(root)
    }

    private fun openMtaServer() {
        val uri = Uri.parse("mtasa://$serverAddress:$serverPort")
        val intent = Intent(Intent.ACTION_VIEW, uri)
        try {
            startActivity(intent)
        } catch (_: Exception) {
            Toast.makeText(
                this,
                "Не найден MTA-клиент, поддерживающий mtasa://",
                Toast.LENGTH_LONG
            ).show()
        }
    }

    private fun matchWrap() = LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT
    )
}
