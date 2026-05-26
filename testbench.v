`timescale 1ns/1ps

module testbench;

    reg clk;
    reg rst;
    integer i;
    integer contador_ciclos;
    integer endereco_byte;
    reg [31:0] palavra_memoria;

    data_path dut (
        .clk(clk),
        .rst(rst)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("saida_ondas.vcd");
        $dumpvars(0, testbench);
    end

    initial begin
        rst = 1;
        contador_ciclos = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        repeat (50) begin
            @(posedge clk);
            contador_ciclos = contador_ciclos + 1;
        end

        $display("\nEstado Final do Banco de Registradores:");
        for (i = 0; i < 32; i = i + 1) begin
            $display("x%0d: %0d (0x%08h)", i, dut.banco_reg.banco[i], dut.banco_reg.banco[i]);
        end

        $display("\nEstado Final da Memoria de Dados (32 primeiras palavras):");
        for (i = 0; i < 32; i = i + 1) begin
            endereco_byte = i * 4;
            palavra_memoria = {
                dut.mem_dados.mem_bytes[endereco_byte + 3],
                dut.mem_dados.mem_bytes[endereco_byte + 2],
                dut.mem_dados.mem_bytes[endereco_byte + 1],
                dut.mem_dados.mem_bytes[endereco_byte + 0]
            };
            $display("mem[%0d]: %0d (0x%08h)", endereco_byte, palavra_memoria, palavra_memoria);
        end

        $display("\nPC Final: %0d (0x%08h)", dut.contador_programa, dut.contador_programa);

        $finish;
    end

endmodule