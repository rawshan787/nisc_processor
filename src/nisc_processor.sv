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
/*
module nisc_processor (
    input   logic           clk     ,
    input   logic           n_rst   ,   // SW9
    input   logic           enable  ,   // SW8
    input   logic   [7:0]   switches,   // SW[7:0]
    
    output  logic   [7:0]   leds    
); 

// Signal Declarations -------------------------------------
logic   [3:0]   prog_addr   ;
logic   [9:0]   prog_instr  ;

logic                   add ;   // Note: Can get rid of all of these
logic                   lwi ;   
logic                   muli;
logic   signed  [6:0]   imm ;
   
assign  add     =   prog_instr[9]  ;
assign  lwi     =   prog_instr[8]  ;
assign  muli    =   prog_instr[7]  ;
assign  imm     =   prog_instr[6:0];

logic   signed  [7:0]   alu_result      ;
logic   signed  [7:0]   wave_data       ;

// Program Counter -----------------------------------------


always_ff @(posedge(clk) or negedge(n_rst)) begin
    if (!n_rst) begin
        prog_addr <= 4'b0000;
    end
    else if (enable) begin
        prog_addr <=    (prog_addr == 4'b1111)  ? 
                        4'b0000                 : 
                        prog_addr + 4'b0001     ;
    end
end

// Control Word Memory --------------------------------------

logic   [9:0] prog_mem[0:15] ; 

initial $readmemb("C:/Users/rawsh/university/EE_Y5/ELEC6234_Embedded/cw/code/project_v6/algo/prog.binary",prog_mem); 

assign  prog_instr  =   prog_mem[prog_addr]     ; 

// Register Bank --------------------------------------------

(* ramstyle = "logic" *) logic signed [7:0] reg_bank [0:1]  ;   // reg_bank[0] = load register used by lwi and muli instruction, reg_bank[1] = accumulation register used by add instruction

assign  leds    =   reg_bank[1]     ;

always_ff @(posedge(clk) or negedge(n_rst)) begin
    if (!n_rst) begin
        reg_bank[0] <=  8'b0        ;
        reg_bank[1] <=  8'b0        ;
    end
    else begin
        if (prog_addr < 4'b1111) begin
            reg_bank[add] <=    lwi         ?
                                wave_data   :
                                alu_result  ;
        end
        else if (!enable) begin
            reg_bank[0] <=  8'b0        ;
            reg_bank[1] <=  8'b0        ;
        end
    end
end

// ALU ------------------------------------------------------
    
logic   signed [15:0]   product     ;

logic   signed [7:0]    operand_1   ;
logic   signed [7:0]    operand_2   ;

assign  operand_1   =   lwi             ?
                        switches        :
                        reg_bank[add]   ;

assign  operand_2   =   add             ?
                        reg_bank[0]     :
                        {imm[6],imm}    ;   // Sign extension

assign  product     =   operand_1 * operand_2   ;

assign  alu_result  =   muli                    ?
                        product[14:7]           :
                        operand_1 + operand_2   ; 
                        
// Data Memory ----------------------------------------------

(* ramstyle = "logic" *) logic signed [7:0] data_mem[0:255] ;        

initial $readmemh("C:/Users/rawsh/university/EE_Y5/ELEC6234_Embedded/cw/code/project_v6/algo/noisy_waveform_wave.hex", data_mem)    ; 

assign  wave_data   =   data_mem[$unsigned(alu_result)] ;  

endmodule




/*
module nisc_processor (
    input   logic           clk     ,
    input   logic           n_rst   ,   // SW9
    input   logic           enable  ,   // SW8
    input   logic   [7:0]   switches,   // SW[7:0]
    
    output  logic   [7:0]   leds    
); 

// Signal Declarations -------------------------------------
logic   [3:0]   prog_addr   ;
logic   [9:0]   prog_instr  ;

logic                   add ;   // Note: Can get rid of all of these
logic                   lwi ;   
logic                   muli;
logic   signed  [6:0]   imm ;
   
assign  add     =   prog_instr[9]  ;
assign  lwi     =   prog_instr[8]  ;
assign  muli    =   prog_instr[7]  ;
assign  imm     =   prog_instr[6:0];

logic   signed  [7:0]   alu_result      ;
logic   signed  [7:0]   wave_data       ;

// Program Counter -----------------------------------------


always_ff @(posedge(clk) or negedge(n_rst)) begin
    if (!n_rst) begin
        prog_addr <= 4'b0000;
    end
    else if (enable) begin
        prog_addr <=    (prog_addr == 4'b1111)  ? 
                        4'b0000                 : 
                        prog_addr + 4'b0001     ;
    end
end

// Control Word Memory --------------------------------------

logic   [9:0] prog_mem[0:15] ; 

initial $readmemb("C:/Users/rawsh/university/EE_Y5/ELEC6234_Embedded/cw/submission/algo/prog.binary",prog_mem); 

assign  prog_instr  =   prog_mem[prog_addr]     ; 

// Register Bank --------------------------------------------

(* ramstyle = "logic" *) logic signed [7:0] reg_bank [0:1]  ;   // reg_bank[0] = load register used by lwi and muli instruction, reg_bank[1] = accumulation register used by add instruction

assign  leds    =   reg_bank[1]     ;

always_ff @(posedge(clk) or negedge(n_rst)) begin
    if (!n_rst) begin
        reg_bank[0] <=  8'b0        ;
        reg_bank[1] <=  8'b0        ;
    end
    else begin
        if (prog_addr < 4'b1111) begin
            reg_bank[add] <=    lwi         ?
                                wave_data   :
                                alu_result  ;
        end
        else if (!enable) begin
            reg_bank[0] <=  8'b0        ;
            reg_bank[1] <=  8'b0        ;
        end
    end
end

// ALU ------------------------------------------------------
    
logic   signed [15:0]   product     ;

logic   signed [7:0]    operand_1   ;
logic   signed [7:0]    operand_2   ;

assign  operand_1   =   lwi             ?
                        switches        :
                        reg_bank[add]   ;

assign  operand_2   =   add             ?
                        reg_bank[0]     :
                        {imm[6],imm}    ;   // Sign extension

assign  product     =   operand_1 * operand_2   ;

assign  alu_result  =   muli                    ?
                        product[14:7]           :
                        operand_1 + operand_2   ; 
                        
// Data Memory ----------------------------------------------

(* ramstyle = "logic" *) logic signed [7:0] data_mem[0:255] ;        

initial $readmemh("C:/Users/rawsh/university/EE_Y5/ELEC6234_Embedded/cw/submission/algo/noisy_waveform_wave.hex", data_mem)    ; 

assign  wave_data   =   data_mem[$unsigned(alu_result)] ;  

endmodule

*/