# 📱 Entrega de Enxoval

Aplicativo mobile desenvolvido em Flutter e Dart para gerenciamento, registro e acompanhamento de entregas de enxovais hospitalares, integrado ao banco de dados Supabase.

O projeto foi desenvolvido para digitalizar processos operacionais da hotelaria hospitalar, facilitando o registro de entregas, a organização das informações e o acompanhamento das atividades realizadas pelos colaboradores.

---

## 📋 Sobre o projeto

O Entrega de Enxoval surgiu da necessidade de simplificar o controle de entregas de enxovais hospitalares, reduzindo a dependência de registros manuais e facilitando a consulta das informações.

O aplicativo permite que os colaboradores registrem as entregas diretamente pelo celular, armazenando os dados de forma centralizada e possibilitando a geração de históricos, planilhas e relatórios.

---

## ✨ Funcionalidades

- Seleção e identificação da colaboradora.
- Registro de entregas de enxovais.
- Seleção do andar e do leito.
- Seleção do tipo de enxoval.
- Seleção do tamanho e da quantidade.
- Registro de entregas normais e extras.
- Identificação automática do período de trabalho.
- Registro de data e horário.
- Campo de observações.
- Consulta ao histórico de entregas.
- Gerenciamento de carrinhos de enxovais.
- Histórico de carrinhos.
- Integração com banco de dados em nuvem.
- Prevenção de envios duplicados durante o salvamento.
- Exportação e organização de dados em Excel por rotinas externas.

---

## 🛏️ Tipos de enxoval

O aplicativo contempla diferentes modalidades de entrega, incluindo:

- Acamado
- Forrado
- Kit Cardíaco

Também permite selecionar os tamanhos disponíveis para cada registro.

---

## 🛠️ Tecnologias utilizadas

| Tecnologia | Finalidade |
|---|---|
| Flutter | Desenvolvimento da interface mobile |
| Dart | Linguagem de programação do aplicativo |
| Supabase | Banco de dados e armazenamento centralizado |
| PostgreSQL | Estruturação e gerenciamento dos dados |
| SQLite | Armazenamento e consulta de dados locais |
| Python | Automação, sincronização e tratamento de dados |
| Excel | Exportação e análise de informações |
| SharedPreferences | Persistência de preferências locais |
| Git | Controle de versão |

---

## 📲 Plataforma

- Android
- Distribuição por APK

---

## ⚙️ Como funciona

1. A colaboradora abre o aplicativo.
2. Seleciona sua identificação.
3. Acessa o menu principal.
4. Inicia um novo registro de entrega.
5. Informa o local, o enxoval, o tamanho e a quantidade.
6. Confirma os dados.
7. O aplicativo envia os registros ao Supabase.
8. As informações ficam disponíveis para consulta e acompanhamento.

---

## 🗄️ Estrutura dos dados

Os registros de entrega incluem informações como:

- Identificador da entrega
- Colaboradora
- Cargo
- Período
- Tipo de entrega
- Andar
- Leito
- Enxoval
- Tamanho
- Quantidade
- Observações
- Data da entrega
- Horário

---

## 📊 Automação e análise de dados

Além do aplicativo mobile, o projeto conta com rotinas externas de automação desenvolvidas em Python para:

- Sincronização de registros entre Supabase e SQLite.
- Exportação de informações para Excel.
- Auditoria e conferência de registros.
- Identificação de divergências entre bases de dados.
- Organização de informações para relatórios.
- Apoio ao acompanhamento operacional.

---

## 🚀 Como executar o projeto

### Pré-requisitos

- Flutter SDK
- Dart SDK
- Android Studio ou VS Code
- Dispositivo Android ou emulador
- Projeto configurado no Supabase

### 1. Clonar o repositório

```bash
git clone URL_DO_REPOSITORIO
```

### 2. Acessar a pasta do projeto

```bash
cd entregadeenxoval
```

### 3. Instalar as dependências

```bash
flutter pub get
```

### 4. Configurar o Supabase

Configure as credenciais do projeto Supabase e as permissões necessárias para o funcionamento do aplicativo.

Não publique credenciais privadas ou chaves administrativas no repositório.

### 5. Executar o aplicativo

```bash
flutter run
```

---

## 📦 Gerar APK

Para gerar uma versão de produção:

```bash
flutter build apk --release
```

O arquivo será gerado em:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## 🎯 Objetivos do projeto

- Digitalizar processos operacionais.
- Reduzir a necessidade de registros manuais.
- Facilitar o acompanhamento das entregas.
- Centralizar informações.
- Melhorar a rastreabilidade dos registros.
- Facilitar a geração de relatórios.
- Contribuir para a organização da hotelaria hospitalar.

---

## 🔒 Privacidade e segurança

O projeto é voltado ao ambiente operacional hospitalar.

Para demonstrações públicas, utilize dados fictícios e imagens que não exponham informações de pacientes, colaboradores ou dados internos da instituição.

As permissões de acesso ao banco de dados devem ser configuradas de acordo com as necessidades do ambiente de produção.

---

## 👩‍💻 Desenvolvedora

**Bruna Oliveira**

Estudante de Engenharia de Software.

Desenvolvimento de aplicativos mobile, sistemas web, automações e soluções digitais voltadas à melhoria de processos.

---

## 📄 Licença

Projeto desenvolvido para aplicação operacional e apresentação de competências profissionais.

A utilização, reprodução ou distribuição do código deve respeitar as autorizações aplicáveis ao projeto.