using System;
using System.Windows.Forms;

namespace HemocentroApp
{
    static class Program
    {
        // Ponto de entrada principal da aplicacao Windows Forms
        [STAThread]
        static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new Form1());
        }
    }
}
