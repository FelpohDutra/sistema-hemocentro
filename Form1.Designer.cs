using System;
using System.Drawing;
using System.Windows.Forms;

namespace HemocentroApp
{
    partial class Form1
    {
        private System.ComponentModel.IContainer components = null;

        private TabControl tabPrincipal;
        private TabPage tabDoadores;
        private TabPage tabTriagemDoacao;
        private TabPage tabComponentesExames;
        private TabPage tabHospitaisLiberacoes;
        private TabPage tabConsultas;

        // Aba 1: Doadores
        private TextBox txtDoadorNome, txtDoadorCpf, txtDoadorEmail, txtDoadorCidade, txtDoadorTelefone, txtDoadorBusca;
        private DateTimePicker dtpDoadorNasc;
        private ComboBox cboDoadorSexo, cboDoadorTipo;
        private Button btnDoadorNovo, btnDoadorSalvar, btnDoadorExcluir, btnDoadorBuscar;
        private DataGridView dgvDoadores;
        private Label lblTotalDoadores;

        // Aba 2: Triagem e Doacao
        private GroupBox grpTriagem, grpDoacao;
        private ComboBox cboTriagemDoador, cboDoacaoTriagem, cboBolsaTipo;
        private TextBox txtTriagemPeso, txtTriagemHb, txtTriagemPressao, txtTriagemMotivo;
        private CheckBox chkTriagemApto;
        private Button btnTriagemSalvar, btnDoacaoSalvar;
        private TextBox txtDoacaoLocal, txtDoacaoResp, txtBolsaEtiqueta, txtBolsaVolume;
        private DataGridView dgvTriagens;

        // Aba 3: Hemocomponentes e Exames
        private GroupBox grpHemo, grpExame;
        private ComboBox cboHemoBolsa, cboHemoTipo, cboExameBolsa, cboExameTipo, cboExameResultado, cboDescarteMotivo;
        private TextBox txtHemoVolume, txtHemoExtra1, txtHemoExtra2, txtExameLote, txtExameResp;
        private DateTimePicker dtpHemoValidade;
        private Label lblHemoExtra1, lblHemoExtra2;
        private Button btnHemoSalvar, btnExameSalvar, btnDescartarHemo;
        private DataGridView dgvHemocomponentes;

        // Aba 4: Hospitais e Liberacoes
        private GroupBox grpHospital, grpReqLib;
        private TextBox txtHospNome, txtHospCnpj, txtHospCidade, txtHospTel, txtItemQtd, txtLibResp;
        private CheckBox chkHospConveniado;
        private Button btnHospNovo, btnHospSalvar, btnHospExcluir, btnReqSalvar, btnLibSalvar;
        private ComboBox cboReqHospital, cboReqPrio, cboItemComp, cboItemTipo, cboLibReq, cboLibHemo;
        private DataGridView dgvHospitais, dgvRequisicoes;

        // Aba 5: Consultas E6
        private ComboBox cboConsultas;
        private Button btnExecutarConsulta;
        private Label lblConsultaResumo;
        private DataGridView dgvConsultas;

        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
                components.Dispose();
            base.Dispose(disposing);
        }

        private Label CriarLabel(string texto, int x, int y)
        {
            return new Label
            {
                Text = texto,
                Location = new Point(x, y),
                AutoSize = true
            };
        }

        private DataGridView CriarGrid(int x, int y, int w, int h)
        {
            return new DataGridView
            {
                Location = new Point(x, y),
                Size = new Size(w, h),
                ReadOnly = true,
                AllowUserToAddRows = false,
                AllowUserToDeleteRows = false,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                MultiSelect = false,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right | AnchorStyles.Bottom
            };
        }

        private void InitializeComponent()
        {
            this.components = new System.ComponentModel.Container();
            this.Text = "Sistema de Controle de Hemocentro";
            this.Size = new Size(1080, 700);
            this.StartPosition = FormStartPosition.CenterScreen;

            this.tabPrincipal = new TabControl();
            this.tabPrincipal.Dock = DockStyle.Fill;

            this.tabDoadores = new TabPage("Doadores");
            this.tabTriagemDoacao = new TabPage("Triagem e Doação");
            this.tabComponentesExames = new TabPage("Hemocomponentes e Exames");
            this.tabHospitaisLiberacoes = new TabPage("Hospitais e Liberações");
            this.tabConsultas = new TabPage("Consultas (E6)");

            InicializarAbaDoadores();
            InicializarAbaTriagemDoacao();
            InicializarAbaComponentesExames();
            InicializarAbaHospitaisLiberacoes();
            InicializarAbaConsultas();

            this.tabPrincipal.TabPages.Add(this.tabDoadores);
            this.tabPrincipal.TabPages.Add(this.tabTriagemDoacao);
            this.tabPrincipal.TabPages.Add(this.tabComponentesExames);
            this.tabPrincipal.TabPages.Add(this.tabHospitaisLiberacoes);
            this.tabPrincipal.TabPages.Add(this.tabConsultas);

            this.Controls.Add(this.tabPrincipal);
        }

        private void InicializarAbaDoadores()
        {
            tabDoadores.Controls.Add(CriarLabel("Nome completo:", 16, 16));
            txtDoadorNome = new TextBox { Location = new Point(16, 36), Width = 280 };
            tabDoadores.Controls.Add(txtDoadorNome);

            tabDoadores.Controls.Add(CriarLabel("CPF (11 dígitos):", 312, 16));
            txtDoadorCpf = new TextBox { Location = new Point(312, 36), Width = 140, MaxLength = 11 };
            tabDoadores.Controls.Add(txtDoadorCpf);

            tabDoadores.Controls.Add(CriarLabel("Nascimento:", 468, 16));
            dtpDoadorNasc = new DateTimePicker { Location = new Point(468, 36), Width = 130, Format = DateTimePickerFormat.Short };
            tabDoadores.Controls.Add(dtpDoadorNasc);

            tabDoadores.Controls.Add(CriarLabel("Sexo:", 614, 16));
            cboDoadorSexo = new ComboBox { Location = new Point(614, 36), Width = 70, DropDownStyle = ComboBoxStyle.DropDownList };
            cboDoadorSexo.Items.AddRange(new object[] { "M", "F" });
            cboDoadorSexo.SelectedIndex = 0;
            tabDoadores.Controls.Add(cboDoadorSexo);

            tabDoadores.Controls.Add(CriarLabel("Tipo Sanguíneo (cad.):", 700, 16));
            cboDoadorTipo = new ComboBox { Location = new Point(700, 36), Width = 130, DropDownStyle = ComboBoxStyle.DropDownList };
            cboDoadorTipo.Items.AddRange(new object[] { "(Nao informado)", "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-" });
            cboDoadorTipo.SelectedIndex = 0;
            tabDoadores.Controls.Add(cboDoadorTipo);

            tabDoadores.Controls.Add(CriarLabel("E-mail:", 16, 72));
            txtDoadorEmail = new TextBox { Location = new Point(16, 92), Width = 240 };
            tabDoadores.Controls.Add(txtDoadorEmail);

            tabDoadores.Controls.Add(CriarLabel("Cidade:", 272, 72));
            txtDoadorCidade = new TextBox { Location = new Point(272, 92), Width = 180 };
            tabDoadores.Controls.Add(txtDoadorCidade);

            tabDoadores.Controls.Add(CriarLabel("Telefone principal:", 468, 72));
            txtDoadorTelefone = new TextBox { Location = new Point(468, 92), Width = 150 };
            tabDoadores.Controls.Add(txtDoadorTelefone);

            btnDoadorNovo = new Button { Text = "Novo", Location = new Point(640, 90), Width = 80 };
            btnDoadorNovo.Click += btnDoadorNovo_Click;
            tabDoadores.Controls.Add(btnDoadorNovo);

            btnDoadorSalvar = new Button { Text = "Salvar", Location = new Point(728, 90), Width = 85 };
            btnDoadorSalvar.Click += btnDoadorSalvar_Click;
            tabDoadores.Controls.Add(btnDoadorSalvar);

            btnDoadorExcluir = new Button { Text = "Excluir", Location = new Point(821, 90), Width = 85 };
            btnDoadorExcluir.Click += btnDoadorExcluir_Click;
            tabDoadores.Controls.Add(btnDoadorExcluir);

            tabDoadores.Controls.Add(CriarLabel("Buscar por nome:", 16, 134));
            txtDoadorBusca = new TextBox { Location = new Point(125, 131), Width = 240 };
            tabDoadores.Controls.Add(txtDoadorBusca);

            btnDoadorBuscar = new Button { Text = "Buscar", Location = new Point(375, 129), Width = 85 };
            btnDoadorBuscar.Click += btnDoadorBuscar_Click;
            tabDoadores.Controls.Add(btnDoadorBuscar);

            lblTotalDoadores = new Label { Text = "Total: 0", Location = new Point(480, 134), AutoSize = true };
            tabDoadores.Controls.Add(lblTotalDoadores);

            dgvDoadores = CriarGrid(16, 168, 1020, 440);
            dgvDoadores.CellClick += dgvDoadores_CellClick;
            tabDoadores.Controls.Add(dgvDoadores);
        }

        private void InicializarAbaTriagemDoacao()
        {
            grpTriagem = new GroupBox { Text = "Registrar Triagem Clínica", Location = new Point(16, 14), Size = new Size(495, 225) };
            grpTriagem.Controls.Add(CriarLabel("Doador:", 14, 26));
            cboTriagemDoador = new ComboBox { Location = new Point(14, 46), Width = 280, DropDownStyle = ComboBoxStyle.DropDownList };
            grpTriagem.Controls.Add(cboTriagemDoador);

            grpTriagem.Controls.Add(CriarLabel("Peso (kg):", 310, 26));
            txtTriagemPeso = new TextBox { Location = new Point(310, 46), Width = 80, Text = "70.0" };
            grpTriagem.Controls.Add(txtTriagemPeso);

            grpTriagem.Controls.Add(CriarLabel("Hemoglobina:", 400, 26));
            txtTriagemHb = new TextBox { Location = new Point(400, 46), Width = 80, Text = "14.0" };
            grpTriagem.Controls.Add(txtTriagemHb);

            grpTriagem.Controls.Add(CriarLabel("Pressão Arterial:", 14, 82));
            txtTriagemPressao = new TextBox { Location = new Point(14, 102), Width = 120, Text = "120x80" };
            grpTriagem.Controls.Add(txtTriagemPressao);

            chkTriagemApto = new CheckBox { Text = "Apto para doação", Location = new Point(155, 104), Checked = true, AutoSize = true };
            chkTriagemApto.CheckedChanged += chkTriagemApto_CheckedChanged;
            grpTriagem.Controls.Add(chkTriagemApto);

            grpTriagem.Controls.Add(CriarLabel("Motivo da reprovação (se inapto):", 14, 136));
            txtTriagemMotivo = new TextBox { Location = new Point(14, 156), Width = 340, Enabled = false };
            grpTriagem.Controls.Add(txtTriagemMotivo);

            btnTriagemSalvar = new Button { Text = "Salvar Triagem", Location = new Point(365, 154), Width = 115 };
            btnTriagemSalvar.Click += btnTriagemSalvar_Click;
            grpTriagem.Controls.Add(btnTriagemSalvar);
            tabTriagemDoacao.Controls.Add(grpTriagem);

            grpDoacao = new GroupBox { Text = "Registrar Doação e Bolsa", Location = new Point(528, 14), Size = new Size(508, 225) };
            grpDoacao.Controls.Add(CriarLabel("Triagem aprovada (sem doação):", 14, 26));
            cboDoacaoTriagem = new ComboBox { Location = new Point(14, 46), Width = 280, DropDownStyle = ComboBoxStyle.DropDownList };
            grpDoacao.Controls.Add(cboDoacaoTriagem);

            grpDoacao.Controls.Add(CriarLabel("Local da coleta:", 308, 26));
            txtDoacaoLocal = new TextBox { Location = new Point(308, 46), Width = 185, Text = "Sede Piracicaba" };
            grpDoacao.Controls.Add(txtDoacaoLocal);

            grpDoacao.Controls.Add(CriarLabel("Responsável coleta:", 14, 82));
            txtDoacaoResp = new TextBox { Location = new Point(14, 102), Width = 190, Text = "Enf. Carla Nogueira" };
            grpDoacao.Controls.Add(txtDoacaoResp);

            grpDoacao.Controls.Add(CriarLabel("Etiqueta Bolsa:", 216, 82));
            txtBolsaEtiqueta = new TextBox { Location = new Point(216, 102), Width = 140 };
            grpDoacao.Controls.Add(txtBolsaEtiqueta);

            grpDoacao.Controls.Add(CriarLabel("Volume (ml):", 368, 82));
            txtBolsaVolume = new TextBox { Location = new Point(368, 102), Width = 125, Text = "450" };
            grpDoacao.Controls.Add(txtBolsaVolume);

            grpDoacao.Controls.Add(CriarLabel("Tipo Sanguíneo Confirmado:", 14, 136));
            cboBolsaTipo = new ComboBox { Location = new Point(14, 156), Width = 140, DropDownStyle = ComboBoxStyle.DropDownList };
            cboBolsaTipo.Items.AddRange(new object[] { "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-" });
            cboBolsaTipo.SelectedIndex = 0;
            grpDoacao.Controls.Add(cboBolsaTipo);

            btnDoacaoSalvar = new Button { Text = "Registrar Doação + Bolsa", Location = new Point(298, 154), Width = 195 };
            btnDoacaoSalvar.Click += btnDoacaoSalvar_Click;
            grpDoacao.Controls.Add(btnDoacaoSalvar);
            tabTriagemDoacao.Controls.Add(grpDoacao);

            dgvTriagens = CriarGrid(16, 250, 1020, 360);
            tabTriagemDoacao.Controls.Add(dgvTriagens);
        }

        private void InicializarAbaComponentesExames()
        {
            grpHemo = new GroupBox { Text = "Fracionar Bolsa em Hemocomponente", Location = new Point(16, 14), Size = new Size(495, 225) };
            grpHemo.Controls.Add(CriarLabel("Bolsa:", 14, 26));
            cboHemoBolsa = new ComboBox { Location = new Point(14, 46), Width = 230, DropDownStyle = ComboBoxStyle.DropDownList };
            grpHemo.Controls.Add(cboHemoBolsa);

            grpHemo.Controls.Add(CriarLabel("Tipo Componente:", 258, 26));
            cboHemoTipo = new ComboBox { Location = new Point(258, 46), Width = 135, DropDownStyle = ComboBoxStyle.DropDownList };
            cboHemoTipo.Items.AddRange(new object[] { "HEMACIAS", "PLASMA", "PLAQUETAS" });
            cboHemoTipo.SelectedIndex = 0;
            cboHemoTipo.SelectedIndexChanged += cboHemoTipo_SelectedIndexChanged;
            grpHemo.Controls.Add(cboHemoTipo);

            grpHemo.Controls.Add(CriarLabel("Volume (ml):", 405, 26));
            txtHemoVolume = new TextBox { Location = new Point(405, 46), Width = 75, Text = "250" };
            grpHemo.Controls.Add(txtHemoVolume);

            grpHemo.Controls.Add(CriarLabel("Validade:", 14, 82));
            dtpHemoValidade = new DateTimePicker { Location = new Point(14, 102), Width = 125, Format = DateTimePickerFormat.Short, Value = DateTime.Today.AddDays(42) };
            grpHemo.Controls.Add(dtpHemoValidade);

            lblHemoExtra1 = CriarLabel("Hematócrito (%):", 152, 82);
            grpHemo.Controls.Add(lblHemoExtra1);
            txtHemoExtra1 = new TextBox { Location = new Point(152, 102), Width = 145, Text = "65.0" };
            grpHemo.Controls.Add(txtHemoExtra1);

            lblHemoExtra2 = CriarLabel("Solução Conservante:", 310, 82);
            grpHemo.Controls.Add(lblHemoExtra2);
            txtHemoExtra2 = new TextBox { Location = new Point(310, 102), Width = 170, Text = "SAGM" };
            grpHemo.Controls.Add(txtHemoExtra2);

            btnHemoSalvar = new Button { Text = "Salvar Hemocomponente", Location = new Point(310, 158), Width = 170 };
            btnHemoSalvar.Click += btnHemoSalvar_Click;
            grpHemo.Controls.Add(btnHemoSalvar);
            tabComponentesExames.Controls.Add(grpHemo);

            grpExame = new GroupBox { Text = "Lançar Exame Sorológico / Registrar Descarte", Location = new Point(528, 14), Size = new Size(508, 225) };
            grpExame.Controls.Add(CriarLabel("Bolsa:", 14, 26));
            cboExameBolsa = new ComboBox { Location = new Point(14, 46), Width = 175, DropDownStyle = ComboBoxStyle.DropDownList };
            grpExame.Controls.Add(cboExameBolsa);

            grpExame.Controls.Add(CriarLabel("Exame:", 200, 26));
            cboExameTipo = new ComboBox { Location = new Point(200, 46), Width = 175, DropDownStyle = ComboBoxStyle.DropDownList };
            grpExame.Controls.Add(cboExameTipo);

            grpExame.Controls.Add(CriarLabel("Resultado:", 385, 26));
            cboExameResultado = new ComboBox { Location = new Point(385, 46), Width = 110, DropDownStyle = ComboBoxStyle.DropDownList };
            cboExameResultado.Items.AddRange(new object[] { "NAO_REAGENTE", "REAGENTE", "INCONCLUSIVO" });
            cboExameResultado.SelectedIndex = 0;
            grpExame.Controls.Add(cboExameResultado);

            grpExame.Controls.Add(CriarLabel("Lote Reagente:", 14, 82));
            txtExameLote = new TextBox { Location = new Point(14, 102), Width = 125, Text = "LOT-2026-A" };
            grpExame.Controls.Add(txtExameLote);

            grpExame.Controls.Add(CriarLabel("Responsável Técnico:", 152, 82));
            txtExameResp = new TextBox { Location = new Point(152, 102), Width = 185, Text = "Bioq. Andreza Souza" };
            grpExame.Controls.Add(txtExameResp);

            btnExameSalvar = new Button { Text = "Lançar Exame", Location = new Point(350, 100), Width = 145 };
            btnExameSalvar.Click += btnExameSalvar_Click;
            grpExame.Controls.Add(btnExameSalvar);

            grpExame.Controls.Add(CriarLabel("Descartar componente selecionado na grade:", 14, 144));
            cboDescarteMotivo = new ComboBox { Location = new Point(14, 166), Width = 220, DropDownStyle = ComboBoxStyle.DropDownList };
            cboDescarteMotivo.Items.AddRange(new object[] { "VALIDADE_VENCIDA", "VOLUME_INSUFICIENTE", "AVARIA_BOLSA", "OUTRO" });
            cboDescarteMotivo.SelectedIndex = 0;
            grpExame.Controls.Add(cboDescarteMotivo);

            btnDescartarHemo = new Button { Text = "Descartar Componente", Location = new Point(250, 164), Width = 175 };
            btnDescartarHemo.Click += btnDescartarHemo_Click;
            grpExame.Controls.Add(btnDescartarHemo);
            tabComponentesExames.Controls.Add(grpExame);

            dgvHemocomponentes = CriarGrid(16, 250, 1020, 360);
            tabComponentesExames.Controls.Add(dgvHemocomponentes);
        }

        private void InicializarAbaHospitaisLiberacoes()
        {
            grpHospital = new GroupBox { Text = "Cadastro de Hospitais", Location = new Point(16, 14), Size = new Size(495, 215) };
            grpHospital.Controls.Add(CriarLabel("Nome do Hospital:", 14, 24));
            txtHospNome = new TextBox { Location = new Point(14, 44), Width = 280 };
            grpHospital.Controls.Add(txtHospNome);

            grpHospital.Controls.Add(CriarLabel("CNPJ (14 dígitos):", 308, 24));
            txtHospCnpj = new TextBox { Location = new Point(308, 44), Width = 170, MaxLength = 14 };
            grpHospital.Controls.Add(txtHospCnpj);

            grpHospital.Controls.Add(CriarLabel("Cidade:", 14, 78));
            txtHospCidade = new TextBox { Location = new Point(14, 98), Width = 160 };
            grpHospital.Controls.Add(txtHospCidade);

            grpHospital.Controls.Add(CriarLabel("Telefone:", 188, 78));
            txtHospTel = new TextBox { Location = new Point(188, 98), Width = 135 };
            grpHospital.Controls.Add(txtHospTel);

            chkHospConveniado = new CheckBox { Text = "Conveniado", Location = new Point(340, 100), Checked = true, AutoSize = true };
            grpHospital.Controls.Add(chkHospConveniado);

            btnHospNovo = new Button { Text = "Novo", Location = new Point(14, 150), Width = 85 };
            btnHospNovo.Click += btnHospNovo_Click;
            grpHospital.Controls.Add(btnHospNovo);

            btnHospSalvar = new Button { Text = "Salvar Hospital", Location = new Point(110, 150), Width = 120 };
            btnHospSalvar.Click += btnHospSalvar_Click;
            grpHospital.Controls.Add(btnHospSalvar);

            btnHospExcluir = new Button { Text = "Excluir", Location = new Point(242, 150), Width = 85 };
            btnHospExcluir.Click += btnHospExcluir_Click;
            grpHospital.Controls.Add(btnHospExcluir);
            tabHospitaisLiberacoes.Controls.Add(grpHospital);

            grpReqLib = new GroupBox { Text = "Requisição e Liberação", Location = new Point(528, 14), Size = new Size(508, 215) };
            grpReqLib.Controls.Add(CriarLabel("Hospital:", 14, 24));
            cboReqHospital = new ComboBox { Location = new Point(14, 44), Width = 200, DropDownStyle = ComboBoxStyle.DropDownList };
            grpReqLib.Controls.Add(cboReqHospital);

            grpReqLib.Controls.Add(CriarLabel("Prioridade:", 222, 24));
            cboReqPrio = new ComboBox { Location = new Point(222, 44), Width = 100, DropDownStyle = ComboBoxStyle.DropDownList };
            cboReqPrio.Items.AddRange(new object[] { "ROTINA", "URGENTE", "EMERGENCIA" });
            cboReqPrio.SelectedIndex = 0;
            grpReqLib.Controls.Add(cboReqPrio);

            grpReqLib.Controls.Add(CriarLabel("Comp.:", 330, 24));
            cboItemComp = new ComboBox { Location = new Point(330, 44), Width = 95, DropDownStyle = ComboBoxStyle.DropDownList };
            cboItemComp.Items.AddRange(new object[] { "HEMACIAS", "PLASMA", "PLAQUETAS" });
            cboItemComp.SelectedIndex = 0;
            grpReqLib.Controls.Add(cboItemComp);

            grpReqLib.Controls.Add(CriarLabel("Tipo:", 432, 24));
            cboItemTipo = new ComboBox { Location = new Point(432, 44), Width = 62, DropDownStyle = ComboBoxStyle.DropDownList };
            cboItemTipo.Items.AddRange(new object[] { "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-" });
            cboItemTipo.SelectedIndex = 6;
            grpReqLib.Controls.Add(cboItemTipo);

            grpReqLib.Controls.Add(CriarLabel("Qtd:", 14, 78));
            txtItemQtd = new TextBox { Location = new Point(14, 98), Width = 50, Text = "1" };
            grpReqLib.Controls.Add(txtItemQtd);

            btnReqSalvar = new Button { Text = "Criar Requisição", Location = new Point(78, 96), Width = 135 };
            btnReqSalvar.Click += btnReqSalvar_Click;
            grpReqLib.Controls.Add(btnReqSalvar);

            grpReqLib.Controls.Add(CriarLabel("Requisição p/ Liberar:", 14, 136));
            cboLibReq = new ComboBox { Location = new Point(14, 156), Width = 150, DropDownStyle = ComboBoxStyle.DropDownList };
            grpReqLib.Controls.Add(cboLibReq);

            grpReqLib.Controls.Add(CriarLabel("Hemocomponente Disponível:", 172, 136));
            cboLibHemo = new ComboBox { Location = new Point(172, 156), Width = 195, DropDownStyle = ComboBoxStyle.DropDownList };
            grpReqLib.Controls.Add(cboLibHemo);

            txtLibResp = new TextBox { Location = new Point(374, 156), Width = 120, Text = "Biom. Renato" };
            grpReqLib.Controls.Add(txtLibResp);

            btnLibSalvar = new Button { Text = "Liberar", Location = new Point(374, 96), Width = 120 };
            btnLibSalvar.Click += btnLibSalvar_Click;
            grpReqLib.Controls.Add(btnLibSalvar);
            tabHospitaisLiberacoes.Controls.Add(grpReqLib);

            dgvHospitais = CriarGrid(16, 240, 495, 370);
            dgvHospitais.CellClick += dgvHospitais_CellClick;
            tabHospitaisLiberacoes.Controls.Add(dgvHospitais);

            dgvRequisicoes = CriarGrid(528, 240, 508, 370);
            tabHospitaisLiberacoes.Controls.Add(dgvRequisicoes);
        }

        private void InicializarAbaConsultas()
        {
            tabConsultas.Controls.Add(CriarLabel("Selecione uma consulta da entrega E6:", 16, 16));
            cboConsultas = new ComboBox { Location = new Point(16, 38), Width = 780, DropDownStyle = ComboBoxStyle.DropDownList };
            cboConsultas.Items.AddRange(new object[] {
                "1. Estoque atual por tipo sanguíneo e por hemocomponente",
                "2. Bolsas/hemocomponentes que vencem nos próximos 7 dias",
                "3. Doadores aptos a doar hoje, respeitando o intervalo mínimo",
                "4. Taxa de reprovação na triagem, por motivo",
                "5. Hospitais que mais requisitaram no trimestre (últimos 90 dias)",
                "6. (Grupo) Bolsas com divergência de tipagem em relação ao cadastro",
                "7. (Grupo) Bolsas com sorologia reagente e respectivo descarte",
                "8. (Grupo) Concentrados de hemácias compatíveis com receptor A+",
                "9. (Grupo) Hospitais cadastrados sem nenhuma requisição",
                "10. (Grupo) Requisições em aberto ou parciais e seus itens"
            });
            cboConsultas.SelectedIndex = 0;
            tabConsultas.Controls.Add(cboConsultas);

            btnExecutarConsulta = new Button { Text = "Executar Consulta", Location = new Point(810, 36), Width = 150 };
            btnExecutarConsulta.Click += btnExecutarConsulta_Click;
            tabConsultas.Controls.Add(btnExecutarConsulta);

            lblConsultaResumo = new Label { Text = "Registros retornados: 0", Location = new Point(16, 74), AutoSize = true };
            tabConsultas.Controls.Add(lblConsultaResumo);

            dgvConsultas = CriarGrid(16, 102, 1020, 505);
            tabConsultas.Controls.Add(dgvConsultas);
        }
    }
}
