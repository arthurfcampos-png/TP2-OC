`timescale 1ns/1ps

module testbench;

    reg clk;
    reg rst;
    integer i;
    integer contador_ciclos;

    caminho_dados dut (
        .clk(clk),
        .rst(rst)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("simulacao/saida_ondas.vcd");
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

        $display("");
        $display("========================================");
        $display("  SIMULACAO ENCERRADA - ESTADO FINAL    ");
        $display("========================================");

        $display("");
        $display(">>> BANCO DE REGISTRADORES (32 registradores):");
        $display("%-12s %-10s %-12s", "Registrador", "Dec", "Hex");
        $display("------------------------------------");
        for (i = 0; i < 32; i = i + 1) begin
            $display("x%-2d          %-10d 0x%08h",
                i,
                dut.banco_reg.banco[i],
                dut.banco_reg.banco[i]);
        end

        $display("");
        $display(">>> MEMORIA DE DADOS (primeiras 32 palavras - little-endian):");
        $display("%-14s %-10s %-12s", "Endereco", "Dec", "Hex");
        $display("------------------------------------");
        for (i = 0; i < 32; i = i + 1) begin
            $display("mem[%3d]      %-10d 0x%08h",
                i * 4,
                {dut.mem_dados.mem_bytes[i*4+3],
                 dut.mem_dados.mem_bytes[i*4+2],
                 dut.mem_dados.mem_bytes[i*4+1],
                 dut.mem_dados.mem_bytes[i*4+0]},
                {dut.mem_dados.mem_bytes[i*4+3],
                 dut.mem_dados.mem_bytes[i*4+2],
                 dut.mem_dados.mem_bytes[i*4+1],
                 dut.mem_dados.mem_bytes[i*4+0]});
        end

        $display("");
        $display(">>> PC FINAL: %0d (0x%08h)",
            dut.contador_programa,
            dut.contador_programa);

        $display("");
        $display(">>> VERIFICACAO DO RESULTADO:");
        if (dut.mem_dados.mem_bytes[0] === 8'h07)
            $display("    [PASS] mem[0] = 0x07 (7 decimal) - CORRETO");
        else
            $display("    [FAIL] mem[0] = 0x%02h - esperado 0x07",
                dut.mem_dados.mem_bytes[0]);

        if (dut.banco_reg.banco[1] === 32'd7)
            $display("    [PASS] x1 = 7 - CORRETO");
        else
            $display("    [FAIL] x1 = %0d - esperado 7",
                dut.banco_reg.banco[1]);

        if (dut.banco_reg.banco[2] === 32'd7)
            $display("    [PASS] x2 = 7 - CORRETO");
        else
            $display("    [FAIL] x2 = %0d - esperado 7",
                dut.banco_reg.banco[2]);

        $display("");
        $display("========================================");
        $finish;
    end

endmodule
