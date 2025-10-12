module nisc_processor (
    input   logic           clk,
    input   logic           n_rst,    // SW9
    input   logic           enable,   // SW8
    input   logic   [7:0]   switches, // SW[7:0]
    output  logic   [7:0]   leds
);
    // Internal signals
    logic   [3:0]   prog_addr;
    logic   [8:0]   prog_instr;
    logic           add;
    logic           lwi;
    logic signed [6:0] imm;
    logic signed [7:0] sum_acc;
    logic signed [7:0] sum_index;
    logic signed [7:0] wave_data;
    logic signed [7:0] reg_bank [0:1];
    logic   signed [15:0]   product ;

    // Instruction decoding
    assign  add     = prog_instr[8];
    assign  lwi     = prog_instr[7];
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
        .add(add),
        .lwi(lwi),
        .wave_data(wave_data),
        .sum_acc(sum_acc),
        .product(product[14:7]),
        .reg_bank(reg_bank)
    );

    alu alu_ins1 (
        .imm(imm),
        .switches(switches),
        .reg_bank(reg_bank),
        .product(product),
        .sum_acc(sum_acc),
        .sum_index(sum_index)
    );

    data_mem data_mem_ins1 (
        .addr(sum_index),
        .wave_data(wave_data)
    );

endmodule