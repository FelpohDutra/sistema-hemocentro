using System;
using System.Collections.Generic;
using System.Data;
using System.Windows.Forms;

namespace HemocentroApp
{
    public partial class Form1 : Form
    {
        private int idDoadorSelecionado = 0;
        private int idHospitalSelecionado = 0;

        public Form1()
        {
            InitializeComponent();
            AtualizarTudo();
        }

        // Recarrega todas as grades e combos ao iniciar ou apos alteracoes
        private void AtualizarTudo()
        {
            try
            {
                CarregarDoadores();
                CarregarTriagensECombos();
                CarregarHemocomponentesECombos();
                CarregarHospitaisERequisicoes();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao conectar ao MariaDB: " + ex.Message, "Erro de Banco",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        // ================= ABA 1: DOADORES =================

        private void CarregarDoadores(string filtroNome = "")
        {
            string sql =
                "SELECT d.id_doador, d.nome, d.cpf, d.data_nascimento, d.sexo, " +
                "d.tipo_sanguineo_cadastro, d.email, d.cidade, " +
                "(SELECT dt.telefone FROM doador_telefone dt WHERE dt.id_doador = d.id_doador LIMIT 1) AS telefone " +
                "FROM doador d ";

            var parametros = new Dictionary<string, object>();
            if (!string.IsNullOrWhiteSpace(filtroNome))
            {
                sql += "WHERE d.nome LIKE @Busca ";
                parametros["@Busca"] = "%" + filtroNome.Trim() + "%";
            }
            sql += "ORDER BY d.nome";

            dgvDoadores.DataSource = Banco.Consultar(sql, parametros);
            if (dgvDoadores.Columns["id_doador"] != null)
                dgvDoadores.Columns["id_doador"].Visible = false;
            lblTotalDoadores.Text = "Total: " + dgvDoadores.Rows.Count;
        }

        private void LimparCamposDoador()
        {
            idDoadorSelecionado = 0;
            txtDoadorNome.Clear();
            txtDoadorCpf.Clear();
            dtpDoadorNasc.Value = DateTime.Today.AddYears(-25);
            cboDoadorSexo.SelectedIndex = 0;
            cboDoadorTipo.SelectedIndex = 0;
            txtDoadorEmail.Clear();
            txtDoadorCidade.Clear();
            txtDoadorTelefone.Clear();
            txtDoadorNome.Focus();
        }

        private void btnDoadorNovo_Click(object sender, EventArgs e)
        {
            LimparCamposDoador();
        }

        private void btnDoadorSalvar_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtDoadorNome.Text) || txtDoadorCpf.Text.Trim().Length != 11 || string.IsNullOrWhiteSpace(txtDoadorCidade.Text))
            {
                MessageBox.Show("Informe nome, CPF com 11 dígitos e cidade.", "Aviso", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            object tipoCadastro = cboDoadorTipo.SelectedIndex == 0 ? (object)DBNull.Value : cboDoadorTipo.SelectedItem.ToString();
            object email = string.IsNullOrWhiteSpace(txtDoadorEmail.Text) ? (object)DBNull.Value : txtDoadorEmail.Text.Trim();

            try
            {
                if (idDoadorSelecionado == 0)
                {
                    int novoId = Banco.ExecutarEObterId(
                        "INSERT INTO doador (nome, cpf, data_nascimento, sexo, tipo_sanguineo_cadastro, email, cidade) " +
                        "VALUES (@Nome, @Cpf, @Nasc, @Sexo, @Tipo, @Email, @Cidade)",
                        new Dictionary<string, object> {
                            { "@Nome", txtDoadorNome.Text.Trim() },
                            { "@Cpf", txtDoadorCpf.Text.Trim() },
                            { "@Nasc", dtpDoadorNasc.Value.Date },
                            { "@Sexo", cboDoadorSexo.SelectedItem.ToString() },
                            { "@Tipo", tipoCadastro },
                            { "@Email", email },
                            { "@Cidade", txtDoadorCidade.Text.Trim() }
                        });

                    if (!string.IsNullOrWhiteSpace(txtDoadorTelefone.Text))
                    {
                        Banco.ExecutarComando(
                            "INSERT INTO doador_telefone (id_doador, telefone) VALUES (@Id, @Tel)",
                            new Dictionary<string, object> {
                                { "@Id", novoId },
                                { "@Tel", txtDoadorTelefone.Text.Trim() }
                            });
                    }
                    MessageBox.Show("Doador cadastrado com sucesso!");
                }
                else
                {
                    Banco.ExecutarComando(
                        "UPDATE doador SET nome = @Nome, cpf = @Cpf, data_nascimento = @Nasc, sexo = @Sexo, " +
                        "tipo_sanguineo_cadastro = @Tipo, email = @Email, cidade = @Cidade WHERE id_doador = @Id",
                        new Dictionary<string, object> {
                            { "@Id", idDoadorSelecionado },
                            { "@Nome", txtDoadorNome.Text.Trim() },
                            { "@Cpf", txtDoadorCpf.Text.Trim() },
                            { "@Nasc", dtpDoadorNasc.Value.Date },
                            { "@Sexo", cboDoadorSexo.SelectedItem.ToString() },
                            { "@Tipo", tipoCadastro },
                            { "@Email", email },
                            { "@Cidade", txtDoadorCidade.Text.Trim() }
                        });

                    if (!string.IsNullOrWhiteSpace(txtDoadorTelefone.Text))
                    {
                        Banco.ExecutarComando(
                            "INSERT IGNORE INTO doador_telefone (id_doador, telefone) VALUES (@Id, @Tel)",
                            new Dictionary<string, object> {
                                { "@Id", idDoadorSelecionado },
                                { "@Tel", txtDoadorTelefone.Text.Trim() }
                            });
                    }
                    MessageBox.Show("Doador atualizado com sucesso!");
                }

                LimparCamposDoador();
                AtualizarTudo();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao salvar doador: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void dgvDoadores_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex < 0) return;

            DataGridViewRow linha = dgvDoadores.Rows[e.RowIndex];
            idDoadorSelecionado = Convert.ToInt32(linha.Cells["id_doador"].Value);
            txtDoadorNome.Text = linha.Cells["nome"].Value?.ToString();
            txtDoadorCpf.Text = linha.Cells["cpf"].Value?.ToString();
            if (linha.Cells["data_nascimento"].Value != DBNull.Value)
                dtpDoadorNasc.Value = Convert.ToDateTime(linha.Cells["data_nascimento"].Value);
            cboDoadorSexo.SelectedItem = linha.Cells["sexo"].Value?.ToString();
            string tipo = linha.Cells["tipo_sanguineo_cadastro"].Value?.ToString();
            cboDoadorTipo.SelectedIndex = string.IsNullOrEmpty(tipo) ? 0 : cboDoadorTipo.Items.IndexOf(tipo);
            txtDoadorEmail.Text = linha.Cells["email"].Value?.ToString();
            txtDoadorCidade.Text = linha.Cells["cidade"].Value?.ToString();
            txtDoadorTelefone.Text = linha.Cells["telefone"].Value?.ToString();
        }

        private void btnDoadorExcluir_Click(object sender, EventArgs e)
        {
            if (idDoadorSelecionado == 0)
            {
                MessageBox.Show("Selecione um doador na grade para excluir.");
                return;
            }

            if (MessageBox.Show("Confirma a exclusão do doador \"" + txtDoadorNome.Text + "\"?", "Confirmação",
                MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
            {
                try
                {
                    Banco.ExecutarComando(
                        "DELETE FROM doador WHERE id_doador = @Id",
                        new Dictionary<string, object> { { "@Id", idDoadorSelecionado } });
                    MessageBox.Show("Doador excluído!");
                    LimparCamposDoador();
                    AtualizarTudo();
                }
                catch (Exception ex)
                {
                    MessageBox.Show("Não foi possível excluir: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
        }

        private void btnDoadorBuscar_Click(object sender, EventArgs e)
        {
            CarregarDoadores(txtDoadorBusca.Text);
        }

        // ================= ABA 2: TRIAGEM E DOACAO =================

        private void CarregarTriagensECombos()
        {
            DataTable dtDoadores = Banco.Consultar("SELECT id_doador, CONCAT(nome, ' (', cpf, ')') AS rotulo FROM doador ORDER BY nome");
            cboTriagemDoador.DataSource = dtDoadores;
            cboTriagemDoador.DisplayMember = "rotulo";
            cboTriagemDoador.ValueMember = "id_doador";

            // Lista apenas triagens aprovadas que ainda nao geraram doacao
            DataTable dtAptas = Banco.Consultar(
                "SELECT t.id_triagem, CONCAT('#', t.id_triagem, ' - ', d.nome) AS rotulo " +
                "FROM triagem t " +
                "INNER JOIN doador d ON d.id_doador = t.id_doador " +
                "LEFT JOIN doacao dc ON dc.id_triagem = t.id_triagem " +
                "WHERE t.apto = 1 AND dc.id_doacao IS NULL " +
                "ORDER BY t.data_triagem DESC");
            cboDoacaoTriagem.DataSource = dtAptas;
            cboDoacaoTriagem.DisplayMember = "rotulo";
            cboDoacaoTriagem.ValueMember = "id_triagem";

            dgvTriagens.DataSource = Banco.Consultar(
                "SELECT t.id_triagem, d.nome AS doador, t.data_triagem, t.peso_kg, t.hemoglobina_g_dl, " +
                "t.apto, t.motivo_reprovacao, dc.id_doacao, b.codigo_etiqueta, b.tipo_sanguineo_confirmado, b.status_bolsa " +
                "FROM triagem t " +
                "INNER JOIN doador d ON d.id_doador = t.id_doador " +
                "LEFT JOIN doacao dc ON dc.id_triagem = t.id_triagem " +
                "LEFT JOIN bolsa b ON b.id_doacao = dc.id_doacao " +
                "ORDER BY t.data_triagem DESC");
        }

        private void chkTriagemApto_CheckedChanged(object sender, EventArgs e)
        {
            txtTriagemMotivo.Enabled = !chkTriagemApto.Checked;
            if (chkTriagemApto.Checked)
                txtTriagemMotivo.Clear();
        }

        private void btnTriagemSalvar_Click(object sender, EventArgs e)
        {
            if (cboTriagemDoador.SelectedValue == null) return;

            try
            {
                decimal peso = Convert.ToDecimal(txtTriagemPeso.Text.Replace(",", "."), System.Globalization.CultureInfo.InvariantCulture);
                decimal hb = Convert.ToDecimal(txtTriagemHb.Text.Replace(",", "."), System.Globalization.CultureInfo.InvariantCulture);
                int apto = chkTriagemApto.Checked ? 1 : 0;
                object motivo = apto == 1 ? (object)DBNull.Value : (string.IsNullOrWhiteSpace(txtTriagemMotivo.Text) ? (object)DBNull.Value : txtTriagemMotivo.Text.Trim());

                Banco.ExecutarComando(
                    "INSERT INTO triagem (id_doador, data_triagem, peso_kg, hemoglobina_g_dl, pressao_arterial, apto, motivo_reprovacao) " +
                    "VALUES (@Doador, NOW(), @Peso, @Hb, @Pressao, @Apto, @Motivo)",
                    new Dictionary<string, object> {
                        { "@Doador", Convert.ToInt32(cboTriagemDoador.SelectedValue) },
                        { "@Peso", peso },
                        { "@Hb", hb },
                        { "@Pressao", txtTriagemPressao.Text.Trim() },
                        { "@Apto", apto },
                        { "@Motivo", motivo }
                    });

                MessageBox.Show("Triagem registrada com sucesso!");
                CarregarTriagensECombos();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao registrar triagem: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnDoacaoSalvar_Click(object sender, EventArgs e)
        {
            if (cboDoacaoTriagem.SelectedValue == null || string.IsNullOrWhiteSpace(txtBolsaEtiqueta.Text))
            {
                MessageBox.Show("Selecione uma triagem aprovada e informe a etiqueta da bolsa.");
                return;
            }

            try
            {
                int idTriagem = Convert.ToInt32(cboDoacaoTriagem.SelectedValue);
                int volume = Convert.ToInt32(txtBolsaVolume.Text.Trim());
                string tipoConfirmado = cboBolsaTipo.SelectedItem.ToString();

                // Verifica se o tipo confirmado diverge do cadastro do doador
                DataTable dtCad = Banco.Consultar(
                    "SELECT d.tipo_sanguineo_cadastro FROM triagem t " +
                    "INNER JOIN doador d ON d.id_doador = t.id_doador WHERE t.id_triagem = @Id",
                    new Dictionary<string, object> { { "@Id", idTriagem } });
                int divergencia = 0;
                if (dtCad.Rows.Count > 0 && dtCad.Rows[0]["tipo_sanguineo_cadastro"] != DBNull.Value)
                {
                    string tipoCad = dtCad.Rows[0]["tipo_sanguineo_cadastro"].ToString();
                    if (tipoCad != tipoConfirmado)
                        divergencia = 1;
                }

                int idDoacao = Banco.ExecutarEObterId(
                    "INSERT INTO doacao (id_triagem, data_doacao, local_coleta, responsavel_coleta) " +
                    "VALUES (@Triagem, NOW(), @Local, @Resp)",
                    new Dictionary<string, object> {
                        { "@Triagem", idTriagem },
                        { "@Local", txtDoacaoLocal.Text.Trim() },
                        { "@Resp", txtDoacaoResp.Text.Trim() }
                    });

                Banco.ExecutarComando(
                    "INSERT INTO bolsa (id_doacao, codigo_etiqueta, volume_ml, data_coleta, tipo_sanguineo_confirmado, divergencia_tipagem, status_bolsa) " +
                    "VALUES (@Doacao, @Etiqueta, @Volume, CURDATE(), @Tipo, @Div, 'EM_ANALISE')",
                    new Dictionary<string, object> {
                        { "@Doacao", idDoacao },
                        { "@Etiqueta", txtBolsaEtiqueta.Text.Trim() },
                        { "@Volume", volume },
                        { "@Tipo", tipoConfirmado },
                        { "@Div", divergencia }
                    });

                txtBolsaEtiqueta.Clear();
                MessageBox.Show(divergencia == 1
                    ? "Doação e bolsa registradas com alerta de divergência de tipagem!"
                    : "Doação e bolsa registradas com sucesso!");
                AtualizarTudo();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao registrar doação/bolsa: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        // ================= ABA 3: HEMOCOMPONENTES E EXAMES =================

        private void CarregarHemocomponentesECombos()
        {
            DataTable dtBolsas = Banco.Consultar(
                "SELECT id_bolsa, CONCAT(codigo_etiqueta, ' (', tipo_sanguineo_confirmado, ' - ', status_bolsa, ')') AS rotulo " +
                "FROM bolsa WHERE status_bolsa <> 'DESCARTADA' ORDER BY id_bolsa DESC");
            cboHemoBolsa.DataSource = dtBolsas.Copy();
            cboHemoBolsa.DisplayMember = "rotulo";
            cboHemoBolsa.ValueMember = "id_bolsa";

            cboExameBolsa.DataSource = dtBolsas;
            cboExameBolsa.DisplayMember = "rotulo";
            cboExameBolsa.ValueMember = "id_bolsa";

            DataTable dtExames = Banco.Consultar("SELECT id_exame, nome_exame FROM exame_sorologico ORDER BY nome_exame");
            cboExameTipo.DataSource = dtExames;
            cboExameTipo.DisplayMember = "nome_exame";
            cboExameTipo.ValueMember = "id_exame";

            dgvHemocomponentes.DataSource = Banco.Consultar(
                "SELECT h.id_hemocomponente, b.codigo_etiqueta, b.tipo_sanguineo_confirmado, h.tipo_componente, " +
                "h.volume_ml, h.data_processamento, h.data_validade, h.status " +
                "FROM hemocomponente h " +
                "INNER JOIN bolsa b ON b.id_bolsa = h.id_bolsa " +
                "ORDER BY h.id_hemocomponente DESC");
        }

        private void cboHemoTipo_SelectedIndexChanged(object sender, EventArgs e)
        {
            string tipo = cboHemoTipo.SelectedItem.ToString();
            if (tipo == "HEMACIAS")
            {
                lblHemoExtra1.Text = "Hematócrito (%):";
                txtHemoExtra1.Text = "65.0";
                lblHemoExtra2.Visible = true;
                txtHemoExtra2.Visible = true;
                txtHemoExtra2.Text = "SAGM";
                dtpHemoValidade.Value = DateTime.Today.AddDays(42);
            }
            else if (tipo == "PLASMA")
            {
                lblHemoExtra1.Text = "Congelamento (h):";
                txtHemoExtra1.Text = "6";
                lblHemoExtra2.Visible = false;
                txtHemoExtra2.Visible = false;
                dtpHemoValidade.Value = DateTime.Today.AddDays(365);
            }
            else
            {
                lblHemoExtra1.Text = "Contagem Plaquetas:";
                txtHemoExtra1.Text = "5.8 x 10^10";
                lblHemoExtra2.Visible = false;
                txtHemoExtra2.Visible = false;
                dtpHemoValidade.Value = DateTime.Today.AddDays(5);
            }
        }

        private void btnHemoSalvar_Click(object sender, EventArgs e)
        {
            if (cboHemoBolsa.SelectedValue == null) return;

            try
            {
                int idBolsa = Convert.ToInt32(cboHemoBolsa.SelectedValue);
                string tipo = cboHemoTipo.SelectedItem.ToString();
                int vol = Convert.ToInt32(txtHemoVolume.Text.Trim());

                int idHemo = Banco.ExecutarEObterId(
                    "INSERT INTO hemocomponente (id_bolsa, tipo_componente, volume_ml, data_processamento, data_validade, status) " +
                    "VALUES (@Bolsa, @Tipo, @Vol, CURDATE(), @Val, 'DISPONIVEL')",
                    new Dictionary<string, object> {
                        { "@Bolsa", idBolsa },
                        { "@Tipo", tipo },
                        { "@Vol", vol },
                        { "@Val", dtpHemoValidade.Value.Date }
                    });

                // Insere na subclasse correspondente da especializacao
                if (tipo == "HEMACIAS")
                {
                    decimal ht = Convert.ToDecimal(txtHemoExtra1.Text.Replace(",", "."), System.Globalization.CultureInfo.InvariantCulture);
                    Banco.ExecutarComando(
                        "INSERT INTO concentrado_hemacias (id_hemocomponente, hematocrito_pct, solucao_conservante) VALUES (@Id, @Ht, @Sol)",
                        new Dictionary<string, object> { { "@Id", idHemo }, { "@Ht", ht }, { "@Sol", txtHemoExtra2.Text.Trim() } });
                }
                else if (tipo == "PLASMA")
                {
                    int horas = Convert.ToInt32(txtHemoExtra1.Text.Trim());
                    Banco.ExecutarComando(
                        "INSERT INTO plasma (id_hemocomponente, congelamento_horas) VALUES (@Id, @Horas)",
                        new Dictionary<string, object> { { "@Id", idHemo }, { "@Horas", horas } });
                }
                else
                {
                    Banco.ExecutarComando(
                        "INSERT INTO plaquetas (id_hemocomponente, contagem_plaquetas, agitacao_continua) VALUES (@Id, @Cont, 1)",
                        new Dictionary<string, object> { { "@Id", idHemo }, { "@Cont", txtHemoExtra1.Text.Trim() } });
                }

                Banco.ExecutarComando(
                    "UPDATE bolsa SET status_bolsa = 'PROCESSADA' WHERE id_bolsa = @Bolsa AND status_bolsa = 'EM_ANALISE'",
                    new Dictionary<string, object> { { "@Bolsa", idBolsa } });

                MessageBox.Show("Hemocomponente cadastrado com sucesso!");
                AtualizarTudo();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao salvar hemocomponente: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnExameSalvar_Click(object sender, EventArgs e)
        {
            if (cboExameBolsa.SelectedValue == null || cboExameTipo.SelectedValue == null) return;

            try
            {
                int idBolsa = Convert.ToInt32(cboExameBolsa.SelectedValue);
                int idExame = Convert.ToInt32(cboExameTipo.SelectedValue);
                string resultado = cboExameResultado.SelectedItem.ToString();

                int idResultado = Banco.ExecutarEObterId(
                    "INSERT INTO resultado_exame (id_bolsa, id_exame, data_exame, resultado, lote_reagente, responsavel_tecnico) " +
                    "VALUES (@Bolsa, @Exame, NOW(), @Res, @Lote, @Resp)",
                    new Dictionary<string, object> {
                        { "@Bolsa", idBolsa },
                        { "@Exame", idExame },
                        { "@Res", resultado },
                        { "@Lote", txtExameLote.Text.Trim() },
                        { "@Resp", txtExameResp.Text.Trim() }
                    });

                // Se reagente, bloqueia a bolsa e registra descarte vinculado ao exame
                if (resultado == "REAGENTE")
                {
                    Banco.ExecutarComando(
                        "UPDATE bolsa SET status_bolsa = 'DESCARTADA' WHERE id_bolsa = @Bolsa",
                        new Dictionary<string, object> { { "@Bolsa", idBolsa } });
                    Banco.ExecutarComando(
                        "UPDATE hemocomponente SET status = 'DESCARTADO' WHERE id_bolsa = @Bolsa AND status <> 'LIBERADO'",
                        new Dictionary<string, object> { { "@Bolsa", idBolsa } });
                    Banco.ExecutarComando(
                        "INSERT INTO descarte (id_bolsa, id_resultado_exame_motivo, data_descarte, motivo_descarte, observacao) " +
                        "VALUES (@Bolsa, @ResId, NOW(), 'SOROLOGIA_REAGENTE', 'Descarte automatico por resultado sorologico reagente')",
                        new Dictionary<string, object> { { "@Bolsa", idBolsa }, { "@ResId", idResultado } });
                    MessageBox.Show("Exame REAGENTE registrado! A bolsa e seus componentes foram descartados.", "Alerta",
                        MessageBoxButtons.OK, MessageBoxIcon.Warning);
                }
                else
                {
                    MessageBox.Show("Resultado de exame lançado com sucesso!");
                }

                AtualizarTudo();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao lançar exame: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnDescartarHemo_Click(object sender, EventArgs e)
        {
            if (dgvHemocomponentes.CurrentRow == null)
            {
                MessageBox.Show("Selecione um hemocomponente na grade para descartar.");
                return;
            }

            try
            {
                int idHemo = Convert.ToInt32(dgvHemocomponentes.CurrentRow.Cells["id_hemocomponente"].Value);
                string motivo = cboDescarteMotivo.SelectedItem.ToString();

                Banco.ExecutarComando(
                    "UPDATE hemocomponente SET status = 'DESCARTADO' WHERE id_hemocomponente = @Id",
                    new Dictionary<string, object> { { "@Id", idHemo } });
                Banco.ExecutarComando(
                    "INSERT INTO descarte (id_hemocomponente, data_descarte, motivo_descarte, observacao) " +
                    "VALUES (@Id, NOW(), @Motivo, 'Descarte registrado pelo usuario')",
                    new Dictionary<string, object> { { "@Id", idHemo }, { "@Motivo", motivo } });

                MessageBox.Show("Hemocomponente descartado com sucesso!");
                AtualizarTudo();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao descartar hemocomponente: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        // ================= ABA 4: HOSPITAIS E LIBERACOES =================

        private void CarregarHospitaisERequisicoes()
        {
            DataTable dtHosp = Banco.Consultar("SELECT id_hospital, nome, cnpj, cidade, telefone, conveniado FROM hospital ORDER BY nome");
            dgvHospitais.DataSource = dtHosp;
            if (dgvHospitais.Columns["id_hospital"] != null)
                dgvHospitais.Columns["id_hospital"].Visible = false;

            cboReqHospital.DataSource = dtHosp.Copy();
            cboReqHospital.DisplayMember = "nome";
            cboReqHospital.ValueMember = "id_hospital";

            DataTable dtReqAbertas = Banco.Consultar(
                "SELECT r.id_requisicao, CONCAT('#', r.id_requisicao, ' - ', h.nome, ' (', r.status, ')') AS rotulo " +
                "FROM requisicao r INNER JOIN hospital h ON h.id_hospital = r.id_hospital " +
                "WHERE r.status IN ('ABERTA', 'ATENDIDA_PARCIAL') ORDER BY r.data_requisicao DESC");
            cboLibReq.DataSource = dtReqAbertas;
            cboLibReq.DisplayMember = "rotulo";
            cboLibReq.ValueMember = "id_requisicao";

            DataTable dtDisp = Banco.Consultar(
                "SELECT h.id_hemocomponente, CONCAT('#', h.id_hemocomponente, ' ', h.tipo_componente, ' ', b.tipo_sanguineo_confirmado) AS rotulo " +
                "FROM hemocomponente h INNER JOIN bolsa b ON b.id_bolsa = h.id_bolsa " +
                "WHERE h.status = 'DISPONIVEL' AND h.data_validade >= CURDATE() ORDER BY h.data_validade ASC");
            cboLibHemo.DataSource = dtDisp;
            cboLibHemo.DisplayMember = "rotulo";
            cboLibHemo.ValueMember = "id_hemocomponente";

            dgvRequisicoes.DataSource = Banco.Consultar(
                "SELECT r.id_requisicao, h.nome AS hospital, r.data_requisicao, r.prioridade, r.status, " +
                "ir.tipo_componente, ir.tipo_sanguineo, ir.quantidade_solicitada " +
                "FROM requisicao r " +
                "INNER JOIN hospital h ON h.id_hospital = r.id_hospital " +
                "LEFT JOIN item_requisicao ir ON ir.id_requisicao = r.id_requisicao " +
                "ORDER BY r.data_requisicao DESC");
        }

        private void LimparCamposHospital()
        {
            idHospitalSelecionado = 0;
            txtHospNome.Clear();
            txtHospCnpj.Clear();
            txtHospCidade.Clear();
            txtHospTel.Clear();
            chkHospConveniado.Checked = true;
            txtHospNome.Focus();
        }

        private void btnHospNovo_Click(object sender, EventArgs e)
        {
            LimparCamposHospital();
        }

        private void btnHospSalvar_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtHospNome.Text) || txtHospCnpj.Text.Trim().Length != 14)
            {
                MessageBox.Show("Informe o nome e o CNPJ com 14 dígitos.");
                return;
            }

            try
            {
                int conv = chkHospConveniado.Checked ? 1 : 0;
                if (idHospitalSelecionado == 0)
                {
                    Banco.ExecutarComando(
                        "INSERT INTO hospital (nome, cnpj, cidade, telefone, conveniado) VALUES (@Nome, @Cnpj, @Cidade, @Tel, @Conv)",
                        new Dictionary<string, object> {
                            { "@Nome", txtHospNome.Text.Trim() },
                            { "@Cnpj", txtHospCnpj.Text.Trim() },
                            { "@Cidade", txtHospCidade.Text.Trim() },
                            { "@Tel", txtHospTel.Text.Trim() },
                            { "@Conv", conv }
                        });
                    MessageBox.Show("Hospital cadastrado com sucesso!");
                }
                else
                {
                    Banco.ExecutarComando(
                        "UPDATE hospital SET nome = @Nome, cnpj = @Cnpj, cidade = @Cidade, telefone = @Tel, conveniado = @Conv WHERE id_hospital = @Id",
                        new Dictionary<string, object> {
                            { "@Id", idHospitalSelecionado },
                            { "@Nome", txtHospNome.Text.Trim() },
                            { "@Cnpj", txtHospCnpj.Text.Trim() },
                            { "@Cidade", txtHospCidade.Text.Trim() },
                            { "@Tel", txtHospTel.Text.Trim() },
                            { "@Conv", conv }
                        });
                    MessageBox.Show("Hospital atualizado com sucesso!");
                }

                LimparCamposHospital();
                AtualizarTudo();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao salvar hospital: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void dgvHospitais_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex < 0) return;
            DataGridViewRow linha = dgvHospitais.Rows[e.RowIndex];
            idHospitalSelecionado = Convert.ToInt32(linha.Cells["id_hospital"].Value);
            txtHospNome.Text = linha.Cells["nome"].Value?.ToString();
            txtHospCnpj.Text = linha.Cells["cnpj"].Value?.ToString();
            txtHospCidade.Text = linha.Cells["cidade"].Value?.ToString();
            txtHospTel.Text = linha.Cells["telefone"].Value?.ToString();
            chkHospConveniado.Checked = Convert.ToInt32(linha.Cells["conveniado"].Value) == 1;
        }

        private void btnHospExcluir_Click(object sender, EventArgs e)
        {
            if (idHospitalSelecionado == 0)
            {
                MessageBox.Show("Selecione um hospital na grade para excluir.");
                return;
            }

            if (MessageBox.Show("Confirma a exclusão do hospital \"" + txtHospNome.Text + "\"?", "Confirmação",
                MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
            {
                try
                {
                    Banco.ExecutarComando(
                        "DELETE FROM hospital WHERE id_hospital = @Id",
                        new Dictionary<string, object> { { "@Id", idHospitalSelecionado } });
                    MessageBox.Show("Hospital excluído!");
                    LimparCamposHospital();
                    AtualizarTudo();
                }
                catch (Exception ex)
                {
                    MessageBox.Show("Não foi possível excluir: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
        }

        private void btnReqSalvar_Click(object sender, EventArgs e)
        {
            if (cboReqHospital.SelectedValue == null) return;

            try
            {
                int idHosp = Convert.ToInt32(cboReqHospital.SelectedValue);
                int qtd = Convert.ToInt32(txtItemQtd.Text.Trim());

                int idReq = Banco.ExecutarEObterId(
                    "INSERT INTO requisicao (id_hospital, data_requisicao, prioridade, status) VALUES (@Hosp, NOW(), @Prio, 'ABERTA')",
                    new Dictionary<string, object> {
                        { "@Hosp", idHosp },
                        { "@Prio", cboReqPrio.SelectedItem.ToString() }
                    });

                Banco.ExecutarComando(
                    "INSERT INTO item_requisicao (id_requisicao, numero_item, tipo_componente, tipo_sanguineo, quantidade_solicitada) " +
                    "VALUES (@Req, 1, @Comp, @Tipo, @Qtd)",
                    new Dictionary<string, object> {
                        { "@Req", idReq },
                        { "@Comp", cboItemComp.SelectedItem.ToString() },
                        { "@Tipo", cboItemTipo.SelectedItem.ToString() },
                        { "@Qtd", qtd }
                    });

                MessageBox.Show("Requisição criada com sucesso!");
                AtualizarTudo();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao criar requisição: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnLibSalvar_Click(object sender, EventArgs e)
        {
            if (cboLibReq.SelectedValue == null || cboLibHemo.SelectedValue == null)
            {
                MessageBox.Show("Selecione uma requisição em aberto e um hemocomponente disponível.");
                return;
            }

            try
            {
                int idReq = Convert.ToInt32(cboLibReq.SelectedValue);
                int idHemo = Convert.ToInt32(cboLibHemo.SelectedValue);

                Banco.ExecutarComando(
                    "INSERT INTO liberacao (id_requisicao, id_hemocomponente, data_liberacao, responsavel_liberacao) " +
                    "VALUES (@Req, @Hemo, NOW(), @Resp)",
                    new Dictionary<string, object> {
                        { "@Req", idReq },
                        { "@Hemo", idHemo },
                        { "@Resp", txtLibResp.Text.Trim() }
                    });

                Banco.ExecutarComando(
                    "UPDATE hemocomponente SET status = 'LIBERADO' WHERE id_hemocomponente = @Hemo",
                    new Dictionary<string, object> { { "@Hemo", idHemo } });

                Banco.ExecutarComando(
                    "UPDATE requisicao SET status = 'ATENDIDA' WHERE id_requisicao = @Req",
                    new Dictionary<string, object> { { "@Req", idReq } });

                MessageBox.Show("Hemocomponente liberado com sucesso!");
                AtualizarTudo();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao liberar hemocomponente: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        // ================= ABA 5: CONSULTAS (E6) =================

        private void btnExecutarConsulta_Click(object sender, EventArgs e)
        {
            string[] consultas = new string[]
            {
                // 1. Estoque atual por tipo sanguineo e por hemocomponente
                "SELECT b.tipo_sanguineo_confirmado AS tipo_sanguineo, h.tipo_componente, COUNT(*) AS quantidade_unidades, SUM(h.volume_ml) AS volume_total_ml " +
                "FROM hemocomponente h INNER JOIN bolsa b ON b.id_bolsa = h.id_bolsa " +
                "WHERE h.status = 'DISPONIVEL' AND h.data_validade >= CURDATE() " +
                "GROUP BY b.tipo_sanguineo_confirmado, h.tipo_componente ORDER BY b.tipo_sanguineo_confirmado, h.tipo_componente",

                // 2. Bolsas/hemocomponentes que vencem nos proximos 7 dias
                "SELECT b.codigo_etiqueta, b.tipo_sanguineo_confirmado AS tipo_sanguineo, h.id_hemocomponente, h.tipo_componente, h.data_validade, " +
                "DATEDIFF(h.data_validade, CURDATE()) AS dias_para_vencer, h.status " +
                "FROM hemocomponente h INNER JOIN bolsa b ON b.id_bolsa = h.id_bolsa " +
                "WHERE h.status = 'DISPONIVEL' AND h.data_validade BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY) " +
                "ORDER BY h.data_validade ASC, b.codigo_etiqueta",

                // 3. Doadores aptos a doar hoje respeitando o intervalo minimo
                "SELECT d.id_doador, d.nome, d.sexo, TIMESTAMPDIFF(YEAR, d.data_nascimento, CURDATE()) AS idade, r.intervalo_min_dias, " +
                "DATE(MAX(dc.data_doacao)) AS ultima_doacao, " +
                "CASE WHEN MAX(dc.data_doacao) IS NULL THEN 'Nunca doou' ELSE CONCAT(DATEDIFF(CURDATE(), DATE(MAX(dc.data_doacao))), ' dias') END AS tempo_desde_ultima " +
                "FROM doador d INNER JOIN regra_intervalo_doacao r ON r.sexo = d.sexo " +
                "LEFT JOIN triagem t ON t.id_doador = d.id_doador LEFT JOIN doacao dc ON dc.id_triagem = t.id_triagem " +
                "GROUP BY d.id_doador, d.nome, d.sexo, d.data_nascimento, r.intervalo_min_dias " +
                "HAVING MAX(dc.data_doacao) IS NULL OR DATEDIFF(CURDATE(), DATE(MAX(dc.data_doacao))) >= r.intervalo_min_dias ORDER BY d.nome",

                // 4. Taxa de reprovacao na triagem, por motivo
                "SELECT t.motivo_reprovacao, COUNT(*) AS qtd_reprovacoes, " +
                "ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM triagem), 2) AS taxa_sobre_total_pct, " +
                "ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM triagem WHERE apto = 0), 2) AS taxa_entre_reprovados_pct " +
                "FROM triagem t WHERE t.apto = 0 GROUP BY t.motivo_reprovacao ORDER BY qtd_reprovacoes DESC",

                // 5. Hospitais que mais requisitaram no trimestre
                "SELECT hp.id_hospital, hp.nome AS hospital, hp.cidade, COUNT(rq.id_requisicao) AS total_requisicoes " +
                "FROM hospital hp INNER JOIN requisicao rq ON rq.id_hospital = hp.id_hospital " +
                "WHERE rq.data_requisicao >= DATE_SUB(NOW(), INTERVAL 90 DAY) " +
                "GROUP BY hp.id_hospital, hp.nome, hp.cidade ORDER BY total_requisicoes DESC, hp.nome",

                // 6. Bolsas com divergencia de tipagem
                "SELECT b.id_bolsa, b.codigo_etiqueta, d.nome AS doador, d.tipo_sanguineo_cadastro, b.tipo_sanguineo_confirmado, b.data_coleta " +
                "FROM bolsa b INNER JOIN doacao dc ON dc.id_doacao = b.id_doacao " +
                "INNER JOIN triagem t ON t.id_triagem = dc.id_triagem INNER JOIN doador d ON d.id_doador = t.id_doador " +
                "WHERE b.divergencia_tipagem = 1",

                // 7. Bolsas com sorologia reagente e descarte
                "SELECT b.codigo_etiqueta, es.nome_exame, re.resultado, re.lote_reagente, ds.data_descarte, ds.motivo_descarte, ds.observacao " +
                "FROM resultado_exame re INNER JOIN bolsa b ON b.id_bolsa = re.id_bolsa " +
                "INNER JOIN exame_sorologico es ON es.id_exame = re.id_exame LEFT JOIN descarte ds ON ds.id_bolsa = b.id_bolsa " +
                "WHERE re.resultado = 'REAGENTE' ORDER BY re.data_exame DESC",

                // 8. Hemacias disponiveis compativeis com receptor A+
                "SELECT h.id_hemocomponente, b.codigo_etiqueta, b.tipo_sanguineo_confirmado AS tipo_doador, ch.hematocrito_pct, ch.solucao_conservante, h.data_validade " +
                "FROM hemocomponente h INNER JOIN concentrado_hemacias ch ON ch.id_hemocomponente = h.id_hemocomponente " +
                "INNER JOIN bolsa b ON b.id_bolsa = h.id_bolsa INNER JOIN compatibilidade_sanguinea cs ON cs.tipo_doador = b.tipo_sanguineo_confirmado " +
                "WHERE cs.tipo_receptor = 'A+' AND h.status = 'DISPONIVEL' AND h.data_validade >= CURDATE() ORDER BY h.data_validade ASC",

                // 9. Hospitais sem nenhuma requisicao
                "SELECT hp.id_hospital, hp.nome, hp.cnpj, hp.cidade, hp.conveniado " +
                "FROM hospital hp LEFT JOIN requisicao rq ON rq.id_hospital = hp.id_hospital " +
                "WHERE rq.id_requisicao IS NULL ORDER BY hp.nome",

                // 10. Requisicoes em aberto ou atendidas parcialmente
                "SELECT rq.id_requisicao, hp.nome AS hospital, rq.data_requisicao, rq.prioridade, rq.status, " +
                "ir.numero_item, ir.tipo_componente, ir.tipo_sanguineo, ir.quantidade_solicitada " +
                "FROM requisicao rq INNER JOIN hospital hp ON hp.id_hospital = rq.id_hospital " +
                "INNER JOIN item_requisicao ir ON ir.id_requisicao = rq.id_requisicao " +
                "WHERE rq.status IN ('ABERTA', 'ATENDIDA_PARCIAL') ORDER BY rq.data_requisicao DESC, rq.id_requisicao, ir.numero_item"
            };

            try
            {
                int idx = cboConsultas.SelectedIndex;
                if (idx < 0 || idx >= consultas.Length) return;

                DataTable resultado = Banco.Consultar(consultas[idx]);
                dgvConsultas.DataSource = resultado;
                lblConsultaResumo.Text = "Registros retornados: " + resultado.Rows.Count;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Erro ao executar consulta: " + ex.Message, "Erro", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}
