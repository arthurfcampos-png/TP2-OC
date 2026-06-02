module top (
    input  wire        CLOCK_50,
    input  wire [3:0]  KEY,
    output wire [17:0] LEDR,
    output wire [6:0]  HEX0,
    output wire [6:0]  HEX1
);

    wire btn_clk   = ~KEY[0]; 
    wire btn_reset = ~KEY[1]; 

    reg [2:0] shift_reg_clk;
    wire clock_pulso;

    always @(posedge CLOCK_50) begin
        shift_reg_clk <= {shift_reg_clk[1:0], btn_clk};
    end

    assign clock_pulso = (shift_reg_clk[2:1] == 2'b01);

    wire [31:0] pc_fio;
    wire [31:0] registrador_debug_fio;

    data_path processador_riscv (
        .clk(clock_pulso),       
        .rst(btn_reset),        
        .pc_out(pc_fio),
        .debug_reg_out(registrador_debug_fio)
    );

    assign LEDR = registrador_debug_fio[17:0];

    wire [4:0] indice_instrucao = pc_fio[6:2];

    decodificador_7seg dec_unidade (
        .entrada(indice_instrucao[3:0]), 
        .saida(HEX0)
    );

    decodificador_7seg dec_dezena (
        .entrada({3'b000, indice_instrucao[4]}), 
        .saida(HEX1)
    );

endmodule