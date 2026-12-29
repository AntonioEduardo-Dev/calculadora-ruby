# app.rb: coração da aplicação.
require "sinatra"

# `helpers` cria métodos que as views (ERB) podem chamar.
# `h(texto)` escapa HTML: use em todo valor digitado pelo usuário,
# senão alguém injeta <script> pelos campos (XSS).
helpers do
  def h(texto)
    Rack::Utils.escape_html(texto.to_s)
  end
end

# Lógica pura da calculadora, separada da parte web (fácil de testar).
# Recebe dois números e um operador; devolve o resultado.
def calcular(a, op, b)
  case op            # `case` compara `op` com cada `when`
  when "+" then a + b
  when "-" then a - b
  when "*" then a * b
  when "/"
    # `raise` lança um erro; quem chamou decide o que fazer com ele.
    raise ZeroDivisionError, "Não dá pra dividir por zero" if b.zero?
    a / b
  else
    raise ArgumentError, "Operação inválida"
  end
end

# Mostra 2.0 como "2", mas mantém 2.5 como "2.5".
def formatar(n)
  n == n.to_i ? n.to_i.to_s : n.round(10).to_s
end

# Rota GET /: abre a página com o formulário vazio.
get "/" do
  erb :index # renderiza views/index.erb
end

# Rota POST /calcular: recebe o formulário.
post "/calcular" do
  # `params` é um hash com os campos enviados ("a", "op", "b").
  # `Float()` converte texto em número e lança erro se o texto for inválido.
  a = Float(params[:a])
  b = Float(params[:b])
  @resultado = formatar(calcular(a, params[:op], b)) # `@` deixa a variável visível no ERB
rescue ArgumentError, TypeError, ZeroDivisionError => e
  # `rescue` captura o erro e mostramos uma mensagem amigável.
  @erro = e.is_a?(ZeroDivisionError) ? e.message : "Digite números válidos"
ensure
  # `ensure` sempre roda: guarda o que foi digitado pra reexibir no form.
  @a, @op, @b = params[:a], params[:op], params[:b]
  return erb :index
end
