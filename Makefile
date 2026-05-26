PYTHON = python
IVERILOG = iverilog
VVP = vvp

ASM = entradas/teste1.asm
INSTRUCOES = entradas/instrucoes.txt
SAIDA = riscv_sim.out

VERILOGS = \
	verilogs/banco_registradores.v \
	verilogs/memoria_instrucoes.v \
	verilogs/memoria_dados.v \
	verilogs/gerador_imediatos.v \
	verilogs/ula.v \
	verilogs/controle_principal.v \
	verilogs/controle_ula.v \
	data_path.v \
	testbench.v

.PHONY: all clean

all:
	$(PYTHON) montador.py $(ASM) --hex --pad 64 -o $(INSTRUCOES)
	$(IVERILOG) -g2005 -o $(SAIDA) $(VERILOGS)
	$(VVP) $(SAIDA)

clean:
	rm -f $(SAIDA) saida_ondas.vcd
