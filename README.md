# 1. Build da imagem (usa o novo Dockerfile)
docker compose build

# 2. Sobe os containers
docker compose up -d

# 3. Cria o banco
docker compose exec web bin/rails db:create db:migrate

# 4. Verifica se tá rodando
docker compose ps
# Deve mostrar: db (healthy) e web (running)

# 5. Testa acessando
curl http://localhost:3000
# Ou abre no navegador: http://localhost:3000

# 6. Logs
docker compose logs -f web

# 7. Console
docker compose exec web bin/rails console

# 8. Roda testes
docker compose exec web bundle exec rspec

# 9. Para tudo
docker compose down

# 10. Para e limpa volumes (cuidado! perde dados do banco)
docker compose down -v