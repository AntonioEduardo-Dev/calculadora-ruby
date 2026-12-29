# Calculadora Ruby + Tailwind

Calculadora web simples para aprender Ruby, Sinatra e Tailwind.

## 1. Rodar com Docker (nada instalado na máquina)

```bash
cd calculadora-ruby
docker compose up --build    # constrói a imagem e sobe o app
```

Abra http://localhost:4567. Pare com `Ctrl+C` ou `docker compose down`.

- Mudou `views/index.erb`? Só recarregue a página.
- Mudou `app.rb`? Rode `docker compose restart`.
- Mudou o `Gemfile`? Rode `docker compose up --build`.

## 2. Arquivos Docker

- `Dockerfile`: receita da imagem. Parte de `ruby:3.3-slim`, instala compilador (puma tem extensão nativa), roda `bundle install` e sobe o app em `0.0.0.0` (necessário para acessar de fora do container).
- `compose.yml`: mapeia a porta `4567` e monta `app.rb` e `views/` como volume, para editar sem rebuild.

## 3. Estrutura

```
calculadora-ruby/
├── Dockerfile       # receita da imagem
├── compose.yml      # como subir o container
├── Gemfile          # dependências (sinatra, rackup, puma)
├── app.rb           # rotas + lógica da calculadora
└── views/index.erb  # HTML com Tailwind
```

## 4. Como funciona (fluxo)

1. Navegador pede `GET /`. O Sinatra executa o bloco `get "/"` e renderiza `views/index.erb`.
2. Você preenche o form e clica em Calcular. O navegador envia `POST /calcular` com `a`, `op`, `b`.
3. O bloco `post "/calcular"` lê `params`, converte com `Float()` e chama `calcular`.
4. O resultado vai para `@resultado`. Variáveis com `@` ficam visíveis no ERB.
5. O ERB mostra o resultado ou o erro.

## 5. Conceitos de Ruby usados

| Conceito         | Onde                       | O que faz                                            |
| ---------------- | -------------------------- | ---------------------------------------------------- |
| `def`          | `calcular`, `formatar` | define método                                       |
| `case / when`  | `calcular`               | escolhe a operação                                 |
| `raise`        | divisão por zero          | lança erro                                          |
| `rescue`       | rota POST                  | captura erro e mostra mensagem                       |
| `ensure`       | rota POST                  | roda sempre, com ou sem erro                         |
| `Float("abc")` | rota POST                  | lança `ArgumentError` se o texto não for número |
| `@variavel`    | rota POST                  | variável de instância, lida pelo ERB               |

## 6. ERB

- `<%= expr %>` imprime o valor.
- `<% codigo %>` executa sem imprimir (ex.: `if`, `each`).
- `<%= h @a %>` escapa HTML com o helper `h` (proteção contra XSS). Use em todo valor vindo do usuário.

## 7. Classes Tailwind usadas

- Layout: `flex items-center justify-center min-h-screen`
- Espaço: `p-6` (padding), `mb-6` (margin-bottom), `space-y-4` (espaço vertical entre filhos)
- Visual: `bg-white rounded-2xl shadow-xl`
- Estado: `hover:bg-indigo-700`, `focus:ring-2`

## 8. Exercícios

1. Adicione potência (`**`) e resto (`%`).
2. Mostre um histórico das últimas contas (dica: array em `session`).
3. Teste `calcular` com Minitest: `assert_equal 5, calcular(2, "+", 3)`.
