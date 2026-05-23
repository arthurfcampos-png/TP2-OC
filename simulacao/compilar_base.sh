#!/bin/bash
# Compilação de sanidade dos módulos base (sem testbench completo)
# Executar a partir da raiz do projeto: bash simulacao/compilar_base.sh
iverilog -g2012 \
  verilogs/banco_registradores.v \
  verilogs/memoria_instrucoes.v \
  verilogs/memoria_dados.v \
  verilogs/gerador_imediatos.v \
  verilogs/ula.v \
  -o simulacao/sanidade_base.out \
  && echo "COMPILACAO OK — nenhum erro de sintaxe" \
  || echo "ERRO — verifique os modulos acima"
