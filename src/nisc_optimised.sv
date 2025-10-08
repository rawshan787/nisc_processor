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

always_ff @(posedge(clk)) begin
        prog_addr <=    (enable & (prog_addr < 4'd15))  ?
                        prog_addr + 4'b0001             :
                        prog_addr   <=  4'd0            ;
end

// Control Word Memory --------------------------------------

logic   [9:0] prog_mem[0:15] ; 

initial $readmemb("C:/Users/rawsh/university/EE_Y5/ELEC6234_Embedded/cw/code/project_v6/algo/prog.binary",prog_mem); 

assign  prog_instr  =   prog_mem[prog_addr]     ; 

// Register Bank --------------------------------------------

(* ramstyle = "logic" *) logic signed [7:0] reg_bank [0:1]  ;   // reg_bank[0] = load register used by lwi and muli instruction, reg_bank[1] = accumulation register used by add instruction

assign  leds    =   reg_bank[1]     ;

always_ff @(posedge(clk)) begin
        // Shouldn't really need a reset
        // Shouldn't need to check if program address is at the end since last instruction just write reg[0] to zero
        reg_bank[0] <=  lwi             ?
                        wave_data       :
                        product[14:7]   ;

        if (enable) begin
            reg_bank[1] <=  add             ?
                            sum_acc         :
                            reg_bank[1]     ;
        end
        else reg_bank[1] <=  8'b0        ;
end

// ALU ------------------------------------------------------

logic   signed [15:0]   product     ;
logic   signed  [7:0]   sum_acc     ;
logic           [7:0]   sum_index   ;

assign  product     =   reg_bank[0] * {imm[6],imm}  ;
assign  sum_acc     =   reg_bank[1] + reg_bank[0]   ;
assign  sum_index   =   switches    + {imm[6],imm}  ;
                        
// Data Memory ----------------------------------------------

(* ramstyle = "logic" *) logic signed [7:0] data_mem[0:255] ;        

initial $readmemh("C:/Users/rawsh/university/EE_Y5/ELEC6234_Embedded/cw/code/project_v6/algo/noisy_waveform_wave.hex", data_mem)    ; 

assign  wave_data   =   data_mem[$unsigned(sum_index)] ;  

endmodule



