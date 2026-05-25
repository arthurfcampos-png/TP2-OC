#!/bin/bash
# Script de compilação e execução da simulação do RISC-V
# Executar a partir da raiz do projeto: bash simulacao/compilar.sh

set -e

echo "=== Compilando modulos do processador RISC-V ==="

iverilog -g2012 \
  -o simulacao/riscv_sim.out \
  verilogs/banco_registradores.v \
  verilogs/memoria_instrucoes.v \
  verilogs/memoria_dados.v \
  verilogs/gerador_imediatos.v \
  verilogs/ula.v \
  verilogs/controle_principal.v \
  verilogs/controle_ula.v \
  verilogs/caminho_dados.v \
  simulacao/bancada_testes.v

echo "=== Compilacao concluida. Executando simulacao ==="
echo ""

vvp simulacao/riscv_sim.out

echo ""
echo "=== Waveform salvo em: simulacao/saida_ondas.vcd ==="
echo "=== Para visualizar: gtkwave simulacao/saida_ondas.vcd ==="

chmod +x simulacao/compilar.sh 2>/dev/null || true
