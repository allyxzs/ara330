# Linguagem principal: Crystal.
# ARA 330 — Álgebra Abstrata em Crystal.
# Ponto de entrada: delega tudo para Ara330::CLI (src/ara330/cli.cr).

require "./ara330/cli"

exit Ara330::CLI.run(ARGV)
