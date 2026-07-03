# Validação de Identidade

Protótipo desenvolvido em Flutter para criação e acompanhamento de solicitações
de validação de identidade. O responsável gera um link temporário, compartilha
com a pessoa que realizará a validação e acompanha o status pelo painel.

Durante o fluxo público, a aplicação solicita autorização para obter a
localização do dispositivo e permite a captura de uma foto com a câmera frontal.

## Funcionalidades

- Cadastro e login de responsáveis por e-mail e senha;
- Criação de links de validação com validade de sete dias;
- Acesso ao processo de validação por link, sem necessidade de login;
- Verificação de links inválidos, expirados, revogados ou já utilizados;
- Solicitação da localização atual mediante autorização do usuário;
- Captura de foto pela câmera frontal com guia visual para posicionar o rosto;
- Acompanhamento das solicitações em tempo real;
- Exibição e cópia das coordenadas recebidas;
- Revogação e exclusão de solicitações;
- Estados de solicitação: pendente, concluída, revogada ou expirada;
- Regras do Firestore para separar dados privados e dados públicos.

## Tecnologias utilizadas

- [Flutter](https://flutter.dev/)
- [Dart](https://dart.dev/)
- [Firebase Authentication](https://firebase.google.com/docs/auth)
- [Cloud Firestore](https://firebase.google.com/docs/firestore)
- [Firebase Hosting](https://firebase.google.com/docs/hosting)
- [Camera](https://pub.dev/packages/camera)
- [Geolocator](https://pub.dev/packages/geolocator)

## Como funciona

1. O responsável cria uma conta ou entra na aplicação.
2. No painel, cria uma solicitação de validação.
3. O sistema gera um link público válido por sete dias.
4. A pessoa abre o link e inicia o processo.
5. Após autorizar a localização, ela captura uma foto com a câmera frontal.
6. O responsável visualiza no painel a conclusão e as coordenadas recebidas.

## Estrutura do projeto

```text
lib/
├── models/       # Modelos das solicitações
├── screens/      # Login, painel e fluxo público de validação
├── services/     # Autenticação, Firestore e localização
├── widgets/      # Componentes visuais reutilizáveis
├── firebase_options.dart
└── main.dart

firestore.rules        # Regras de segurança do banco
firestore.indexes.json # Índices do Firestore
firebase.json          # Configuração do Firestore e Hosting
```

## Pré-requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install);
- Dart SDK (incluído no Flutter);
- Um editor, como VS Code ou Android Studio;
- Um navegador ou dispositivo com câmera e localização;
- Uma conta e um projeto no [Firebase](https://console.firebase.google.com/);
- [Firebase CLI](https://firebase.google.com/docs/cli), para publicar as regras
  e a versão web;
- [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup), para
  configurar o aplicativo.

O projeto requer Dart `3.12.2` ou uma versão compatível com a restrição definida
no arquivo `pubspec.yaml`.

## Configuração do Firebase

1. Crie um projeto no Firebase Console.
2. Em **Authentication**, ative o provedor **E-mail/senha**.
3. Crie um banco de dados no **Cloud Firestore**.
4. Na raiz do projeto, autentique-se e configure o Firebase:

```bash
firebase login
flutterfire configure
```

5. Publique as regras e os índices do Firestore:

```bash
firebase deploy --only firestore
```

O projeto utiliza as coleções:

- `validation_requests`: dados privados acessíveis pelo responsável;
- `public_validation_requests`: estado mínimo necessário para validar o link
  público.

Se você alterar o endereço de publicação, atualize a propriedade `link` em
`lib/models/validation_request.dart`.

## Como executar

Clone o repositório e acesse a pasta:

```bash
git clone URL_DO_REPOSITORIO
cd validacao-identidade
```

Instale as dependências:

```bash
flutter pub get
```

Execute no Chrome:

```bash
flutter run -d chrome
```

Ou confira os dispositivos disponíveis e execute no dispositivo desejado:

```bash
flutter devices
flutter run
```

O navegador ou sistema operacional solicitará acesso à câmera e à localização
durante a validação.

## Publicação da versão web

Gere a aplicação web e publique no Firebase Hosting:

```bash
flutter build web
firebase deploy --only hosting
```

## Testes e análise do código

```bash
flutter analyze
flutter test
```

## Limitações atuais

Este projeto é um protótipo acadêmico. A foto capturada é exibida somente no
dispositivo da pessoa que realiza o processo: ela não é enviada ou armazenada.
Também não há, na versão atual, reconhecimento facial, prova de vida ou
comparação biométrica. A conclusão registrada no Firestore corresponde ao envio
da localização autorizada pelo usuário.

Antes de utilizar uma solução desse tipo em produção, implemente os controles de
segurança, consentimento, privacidade e proteção de dados exigidos para o caso
de uso.

## Licença

Este projeto foi desenvolvido para fins acadêmicos e de aprendizado.
