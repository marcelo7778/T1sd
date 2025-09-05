module TB_Processor #(parameter REG_SIZE=10)();

logic clock;
logic reset;

logic[31:0] instr;
logic[2**REG_SIZE] regbank[32];

IF_SPI spi(.*);

ALU alu(clock, reset, spi);

Processor #(REG_SIZE) meu_proc (
    .clock(clock),
    .reset(reset),
    .instr(instr),
    .regbank(regbank),
    .spi(spi)
);

logic[1:0] opcode;
logic[9:0] regA;
logic[9:0] regB;
logic[9:0] res;

assign {opcode, regA, regB, res} = instr;


enum logic [1:0] { 
    add = 2'b00,
    sub = 2'b01,
    and = 2'b10,
    or  = 2'b11
} opcode_e;

/*
  XX - opcode:
    00 add
    01 sub
    10 and
    11 or
  0000 0000 00 - opa
  0000 0000 00 - opb
  0000 0000 00 - rd
*/

logic[24][31:0] instr_v = {
    {add, 10'd1023, 10'd1023, 10'd1023},
    {sub, 10'd1023, 10'd1023, 10'd1023},
    {or, 10'd1023, 10'd1023, 10'd1023},
    {add, 10'd1023, 10'd1023, 10'd1023},
    {add, 10'd1023, 10'd1023, 10'd1023},
    {and, 10'd1023, 10'd1023, 10'd1023},
    {sub, 10'd1023, 10'd1023, 10'd1023}
};

initial begin
    for (int i = 0; i < $size(instr_v); i++) begin
        instr = instr_v[i];

        while (~ready) #1 display(".");

        unique case (instr[1:0])
            add : res_sv = regbank[regA] + regbank[regB];
            sub : res_sv = regbank[regA] - regbank[regB];
            and : res_sv = regbank[regA] & regbank[regB];
            or  : res_sv = regbank[regA] | regbank[regB];
        endcase

        #150 assert property(@(posedge clock)
            (regbank[res] == res_sv)
        );
        
    end    
end


endmodule