using System.Collections.Generic;
using System.Data;
using MySql.Data.MySqlClient;

namespace HemocentroApp
{
    public class Banco
    {
        // Conexao com o MariaDB do XAMPP: localhost, porta 3306, usuario root sem senha
        private static string connectionString =
            "Server=localhost;Port=3306;Database=hemocentro;Uid=root;Pwd=;SslMode=None;";

        // Executa comandos sem retorno (INSERT, UPDATE, DELETE)
        public static void ExecutarComando(string sql, Dictionary<string, object> parametros = null)
        {
            using (var conn = new MySqlConnection(connectionString))
            {
                conn.Open();
                using (var cmd = new MySqlCommand(sql, conn))
                {
                    if (parametros != null)
                    {
                        foreach (var p in parametros)
                            cmd.Parameters.AddWithValue(p.Key, p.Value);
                    }
                    cmd.ExecuteNonQuery();
                }
            }
        }

        // Executa consultas SELECT e devolve um DataTable para preencher grids e combos
        public static DataTable Consultar(string sql, Dictionary<string, object> parametros = null)
        {
            var tabela = new DataTable();
            using (var conn = new MySqlConnection(connectionString))
            {
                conn.Open();
                using (var cmd = new MySqlCommand(sql, conn))
                {
                    if (parametros != null)
                    {
                        foreach (var p in parametros)
                            cmd.Parameters.AddWithValue(p.Key, p.Value);
                    }

                    using (var adapter = new MySqlDataAdapter(cmd))
                        adapter.Fill(tabela);
                }
            }
            return tabela;
        }

        // Executa um INSERT e retorna o ID gerado pelo AUTO_INCREMENT
        public static int ExecutarEObterId(string sql, Dictionary<string, object> parametros)
        {
            using (var conn = new MySqlConnection(connectionString))
            {
                conn.Open();
                using (var cmd = new MySqlCommand(sql, conn))
                {
                    if (parametros != null)
                    {
                        foreach (var p in parametros)
                            cmd.Parameters.AddWithValue(p.Key, p.Value);
                    }
                    cmd.ExecuteNonQuery();
                    return (int)cmd.LastInsertedId;
                }
            }
        }
    }
}
