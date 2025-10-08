/*

module nisc_processor (
    input   logic           clk,
    input   logic           n_rst,    // SW9
    input   logic           enable,   // SW8
    input   logic   [7:0]   switches, // SW[7:0]
    output  logic   [7:0]   leds
);
    // Internal signals
    logic   [3:0]   prog_addr;
    logic   [9:0]   prog_instr;
    logic           add;
    logic           lwi;
    logic           muli;
    logic signed [6:0] imm;
    logic signed [7:0] alu_result;
    logic signed [7:0] wave_data;
    logic signed [7:0] reg_bank [0:1];

    // Instruction decoding
    assign  add     = prog_instr[9];
    assign  lwi     = prog_instr[8];
    assign  muli    = prog_instr[7];
    assign  imm     = prog_instr[6:0];
    
    // LED output assignment
    assign  leds    = reg_bank[1];

    // Instantiate submodules
    prog_count prog_count_ins1 (
        .clk(clk),
        .n_rst(n_rst),
        .enable(enable),
        .prog_addr(prog_addr)
    );

    prog_mem prog_mem_ins1 (
        .prog_addr(prog_addr),
        .prog_instr(prog_instr)
    );

    reg_bank reg_bank_ins1 (
        .clk(clk),
        .n_rst(n_rst),
        .enable(enable),
        .prog_addr(prog_addr),
        .add(add),
        .lwi(lwi),
        .wave_data(wave_data),
        .alu_result(alu_result),
        .reg_bank(reg_bank)
    );

    alu alu_ins1 (
        .lwi(lwi),
        .add(add),
        .muli(muli),
        .imm(imm),
        .switches(switches),
        .reg_bank(reg_bank),
        .alu_result(alu_result)
    );

    data_mem data_mem_ins1 (
        .addr(alu_result),
        .wave_data(wave_data)
    );

endmodule
*/