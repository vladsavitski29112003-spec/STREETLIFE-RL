using System.Diagnostics;
using System.Drawing;
using System.Windows.Forms;

namespace StreetlifeLauncher;

internal static class Program
{
    [STAThread]
    static void Main()
    {
        ApplicationConfiguration.Initialize();
        Application.Run(new LauncherForm());
    }
}

internal sealed class LauncherForm : Form
{
    private const string ServerIp = "188.127.241.74";
    private const int ServerPort = 1302;

    public LauncherForm()
    {
        Text = "STREETLIFE RL — Launcher";
        StartPosition = FormStartPosition.CenterScreen;
        ClientSize = new Size(720, 470);
        MinimumSize = new Size(620, 420);
        BackColor = Color.FromArgb(12, 20, 33);
        ForeColor = Color.White;
        Font = new Font("Segoe UI", 10);

        var title = new Label { Text = "STREETLIFE RL", Font = new Font("Segoe UI", 30, FontStyle.Bold), ForeColor = Color.FromArgb(205, 244, 115), AutoSize = true, Location = new Point(38, 35) };
        var subtitle = new Label { Text = "MTA ROLEPLAY  •  WINDOWS LAUNCHER", ForeColor = Color.LightGray, AutoSize = true, Location = new Point(43, 91) };
        var card = new Panel { Location = new Point(40, 145), Size = new Size(625, 145), BackColor = Color.FromArgb(25, 39, 59), Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right };
        card.Controls.Add(new Label { Text = "ИГРОВОЙ СЕРВЕР", Font = new Font("Segoe UI", 11, FontStyle.Bold), ForeColor = Color.FromArgb(205, 244, 115), AutoSize = true, Location = new Point(22, 18) });
        card.Controls.Add(new Label { Text = $"{ServerIp}:{ServerPort}\nКлиент: MTA 1.6 (должен быть установлен отдельно)", Font = new Font("Segoe UI", 13), ForeColor = Color.White, AutoSize = true, Location = new Point(22, 54) });
        var play = new Button { Text = "ИГРАТЬ", Location = new Point(40, 320), Size = new Size(220, 54), BackColor = Color.FromArgb(205, 244, 115), ForeColor = Color.FromArgb(12, 20, 33), FlatStyle = FlatStyle.Flat, Font = new Font("Segoe UI", 13, FontStyle.Bold), Cursor = Cursors.Hand };
        play.FlatAppearance.BorderSize = 0;
        play.Click += (_, _) => LaunchGame();
        var website = new LinkLabel { Text = "Открыть сайт проекта", Location = new Point(42, 395), AutoSize = true, LinkColor = Color.FromArgb(205, 244, 115), ActiveLinkColor = Color.White };
        website.LinkClicked += (_, _) => Process.Start(new ProcessStartInfo("https://github.com/vladsavitski29112003-spec/STREETLIFE-RL") { UseShellExecute = true });
        var note = new Label { Text = "Лаунчер запускает установленный MTA через системную ссылку mtasa://. Игровой клиент не входит в эту сборку.", ForeColor = Color.Silver, Location = new Point(285, 328), Size = new Size(370, 70), AutoSize = false };
        Controls.AddRange([title, subtitle, card, play, website, note]);
    }

    private static void LaunchGame()
    {
        try
        {
            Process.Start(new ProcessStartInfo($"mtasa://{ServerIp}:{ServerPort}") { UseShellExecute = true });
        }
        catch (Exception)
        {
            MessageBox.Show("Не удалось открыть MTA. Установи совместимый клиент Multi Theft Auto 1.6 и повтори попытку.", "STREETLIFE RL", MessageBoxButtons.OK, MessageBoxIcon.Warning);
        }
    }
}
