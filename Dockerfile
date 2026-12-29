# Imagem oficial do Ruby: já vem com ruby e bundler.
FROM ruby:3.3-slim

WORKDIR /app

# Compilador C: gems como puma/nio4r compilam extensões nativas na instalação.
RUN apt-get update && apt-get install -y --no-install-recommends build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copia só o Gemfile primeiro: o Docker reaproveita esta camada (cache)
# enquanto as dependências não mudarem.
COPY Gemfile ./
RUN bundle install

# Copia o resto do código.
COPY . .

EXPOSE 4567

# -o 0.0.0.0: escuta fora do container (o padrão localhost não seria acessível).
CMD ["ruby", "app.rb", "-o", "0.0.0.0", "-p", "4567"]
