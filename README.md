# Buscador de CEP

Aplicativo Flutter para consultar CEPs na API [ViaCEP](https://viacep.com.br/), usando o pacote [`http`](https://pub.dev/packages/http).

O endereço retornado é exibido em campos separados para logradouro, bairro, localidade e UF.

## Executar

Com o Flutter instalado, na pasta do projeto:

```bash
flutter pub get
flutter run
```

A permissão de internet para Android já está declarada em `android/app/src/main/AndroidManifest.xml`.
