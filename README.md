# TZK-ADMIN

Ferramenta administrativa do TZK ADB.

## Inicializacao

```bash
./admin.sh init "$HOME/Tzk16cm/tzk_adb/auth_public.pem"
```

A chave privada fica em:

`~/.config/tzk-admin/private.pem`

Ela nunca deve ser publicada, enviada ou adicionada ao Git.

## Gerar credencial

```bash
./admin.sh issue
```

O comando solicita ID, Nick e senha e gera um arquivo `.tzklic` assinado.

Envie o arquivo gerado ao usuario por um canal privado. Nao publique credenciais
no repositorio.

## Seguranca

- O painel verifica a assinatura com a chave publica.
- A senha nao e armazenada em texto puro.
- A chave privada permanece no dispositivo administrativo.
- Perder a chave privada impede a emissao de novas credenciais.
- Este modelo offline nao oferece revogacao remota instantanea.
