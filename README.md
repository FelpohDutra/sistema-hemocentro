# Hemocentro

Projeto integrado das disciplinas de **Linguagem de Programação 1** e **Banco de Dados**, composto pela modelagem completa de um banco de dados relacional em **MariaDB/MySQL** e por uma aplicação desktop CRUD em **C# Windows Forms (.NET Framework 4.7.2)**.

## Contexto

Um hemocentro cadastra doadores, faz a triagem clínica, coleta bolsas e as processa em hemocomponentes (concentrado de hemácias, plasma e plaquetas), que são distribuídos a hospitais conveniados. Cada hemocomponente tem validade e condição de armazenamento próprias. O doador só pode voltar a doar depois de um intervalo mínimo, que é diferente para homens e mulheres.

## Características do Projeto

- **Modelagem Conceitual Estendida (MER):** elaborada no brModelo 3.3.3 com cardinalidades `(mín, máx)` na convenção de Heuser, incluindo especialização total e exclusiva de `HEMOCOMPONENTE`, entidade associativa (`RESULTADO_EXAME`), entidade fraca (`ITEM_REQUISICAO`), autorrelacionamento (`COMPATIVEL_COM`), atributo multivalorado (`telefone` de `DOADOR`).
- **Normalização em 3FN:** as 19 tabelas do banco atendem à Terceira Forma Normal, com justificativas no E3.
- **Compatibilidade ABO/Rh no banco:** tabela de domínio, com decisão e justificativa documentadas no E3.
- **Intervalo mínimo entre doações por sexo:** verificado por consulta SQL, sem armazenar dado derivado.
- **Aplicação simples:** interface Windows Forms organizada em abas, usando a classe `Banco.cs` para acesso ao banco com comandos SQL parametrizados.

## Funcionalidades da Aplicação CRUD

A aplicação (`Form1.cs`) é organizada em abas:

1. **Doadores:** cadastro, busca, edição e exclusão de doadores.
2. **Triagem e Doação:** registro da triagem clínica (com motivo de reprovação) e da doação com a bolsa.
3. **Hemocomponentes e Exames:** fracionamento da bolsa em hemocomponentes, lançamento de exame sorológico e descarte.
4. **Hospitais e Liberações:** cadastro de hospitais, requisições e liberações.
5. **Consultas (E6):** execução das 10 consultas SQL do projeto (5 do enunciado e 5 propostas pelo grupo).

## Resumo das Entregas

| Entrega | Descrição | Arquivos |
|---|---|---|
| **E1** | Minimundo e regras de negócio numeradas em texto corrido. | [Entregas/E1_Minimundo_e_Regras_de_Negocio.pdf](Entregas/E1_Minimundo_e_Regras_de_Negocio.pdf), [.odt](Entregas/E1_Minimundo_Regras_Negocio.odt) |
| **E2** | Modelo Conceitual (MER estendido) no brModelo 3.3.3, imagem exportada e documentação. | [Entregas/E2_Modelo_Conceitual.brM3](Entregas/E2_Modelo_Conceitual.brM3), [Entregas/E2_Modelo_Conceitual.png](Entregas/E2_Modelo_Conceitual.png), [Entregas/E2_Modelo_Conceitual.pdf](Entregas/E2_Modelo_Conceitual.pdf) |
| **E3** | Mapeamento completo para o modelo lógico (19 tabelas, PKs, FKs e justificativas). | [Entregas/E3_Modelo_Logico.pdf](Entregas/E3_Modelo_Logico.pdf) |
| **E4** | Script DDL com `PRIMARY KEY`, `FOREIGN KEY`, `NOT NULL`, `UNIQUE` e `CHECK`. | [sql/E4_ddl.sql](sql/E4_ddl.sql) |
| **E5** | Carga inicial de dados com casos de borda. | [sql/E5_dados_iniciais.sql](sql/E5_dados_iniciais.sql) |
| **E6** | 10 consultas SQL (5 do enunciado + 5 do grupo) e integração na aplicação C#. | [sql/E6_consultas.sql](sql/E6_consultas.sql), [Entregas/E6_Consultas_SQL.pdf](Entregas/E6_Consultas_SQL.pdf) |
| **E7** | 3 comandos que devem falhar (FK, chave e domínio) com a mensagem do SGBD. | [sql/E7_integridade.sql](sql/E7_integridade.sql), [Entregas/E7_Demonstracao_Integridade.pdf](Entregas/E7_Demonstracao_Integridade.pdf) |
| **Resumo** | Documento consolidado de todas as entregas. | [Entregas/ResumoEntregas.pdf](Entregas/ResumoEntregas.pdf) |
| **Dump** | Exportação completa (estrutura e dados) do banco `hemocentro`. | [sql/dump_hemocentro.sql](sql/dump_hemocentro.sql) |

### Modelo Conceitual (MER Estendido)

![Modelo Conceitual - Hemocentro](Entregas/E2_Modelo_Conceitual.png)

## Requisitos

- **Sistema Operacional:** Windows
- **Visual Studio** (carga de trabalho *Desenvolvimento para desktop .NET* e **.NET Framework 4.7.2**)
- **XAMPP** (MariaDB na porta `3306`, usuário `root`, sem senha)
- **MySQL Workbench** (opcional, para executar os scripts SQL)
- **Pacote NuGet:** `MySql.Data` 8.0.33 (restaurado automaticamente pelo Visual Studio)
- **brModelo 3.3.3** (Java JRE) para abrir o arquivo `.brM3`

## Modo de Funcionamento (Como Executar)

### 1. Subir o Banco de Dados
1. Abra o **XAMPP Control Panel** e clique em **Start** no módulo **MySQL**.
2. Importe o banco de uma das duas formas:
   - **Opção rápida (Dump completo):** execute [sql/dump_hemocentro.sql](sql/dump_hemocentro.sql).
   - **Opção passo a passo:** execute [sql/E4_ddl.sql](sql/E4_ddl.sql) e depois [sql/E5_dados_iniciais.sql](sql/E5_dados_iniciais.sql).

### 2. Executar a Aplicação C#
1. Abra a solução [HemocentroApp.sln](HemocentroApp.sln) no **Visual Studio**.
2. Aguarde a restauração do pacote NuGet `MySql.Data` (ou clique com o botão direito na solução e escolha **Restaurar Pacotes NuGet**).
3. Pressione **F5** para compilar e iniciar o sistema.

> Caso o MariaDB local use outra porta ou senha, ajuste a `connectionString` em [Banco.cs](Banco.cs).

### 3. Testar Consultas e Integridade
- As 10 consultas da **E6** podem ser executadas na aba **Consultas (E6)** da aplicação ou rodando [sql/E6_consultas.sql](sql/E6_consultas.sql) no Workbench.
- Os 3 testes da **E7** estão em [sql/E7_integridade.sql](sql/E7_integridade.sql); execute um comando por vez, cada um deve falhar.

## Estrutura do Projeto

```text
Hemocentro/
├── Banco.cs                 # Conexão e métodos parametrizados com MariaDB/MySQL
├── Form1.cs                 # Lógica do CRUD e das consultas SQL (E6)
├── Form1.Designer.cs        # Layout das abas no Windows Forms
├── Program.cs               # Ponto de entrada da aplicação
├── HemocentroApp.csproj     # Projeto .NET Framework 4.7.2 com MySql.Data
├── HemocentroApp.sln        # Solução Visual Studio
├── Entregas/                # Documentação das entregas (.pdf), modelo (.brM3) e imagem (.png)
└── sql/                     # Scripts DDL (E4), dados (E5), consultas (E6), integridade (E7) e dump
```

## Participantes

- Caio Chaves
- Christian Fernandes
- Felipe Dutra
- Pedro Mariotto
- Ricardo de Souza
  
