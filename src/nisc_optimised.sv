module nisc_processor (
    input   logic           clk     ,
    input   logic           n_rst   ,   // SW9
    input   logic           enable  ,   // SW8
    input   logic   [7:0]   switches,   // SW[7:0]
    
    output  logic   [7:0]   leds    
); 

// Signal Declarations ------------------------------------
logic   [3:0]   prog_addr   ;
logic   [8:0]   prog_instr  ;

logic                   add ;   
logic                   lwi ;  
logic   signed  [6:0]   imm ;
   
assign  add     =   prog_instr[8]  ;
assign  lwi     =   prog_instr[7]  ;
assign  imm     =   prog_instr[6:0];

logic   signed  [7:0]   wave_data   ;

logic   signed [15:0]   product     ;
logic   signed  [7:0]   sum_acc     ;
logic           [7:0]   sum_index   ;

// Program Counter -----------------------------------------

always_ff @(posedge(clk) or negedge(n_rst)) begin
    if (!n_rst) begin
        prog_addr   <=  4'd0    ;
    end
    else begin
        if (!enable) begin
            prog_addr   <=  4'd0    ;
        end
        else if (prog_addr == 4'd11) begin
            prog_addr   <=  4'd11   ;
        end
        else begin
            prog_addr   <=  prog_addr   + 4'd1  ;
        end            
    end
end

// Control Word Memory --------------------------------------

logic   [8:0] prog_mem[0:11] ; 

initial $readmemb("C:/Users/rawsh/university/EE_Y5/ELEC6234_Embedded/cw/code/project_v6/algo/prog_v2.binary",prog_mem); 

assign  prog_instr  =   prog_mem[prog_addr]     ; 

// Register Bank --------------------------------------------

logic signed [7:0] reg_bank [0:1]  ;   // reg_bank[0] = load register used by lwi and muli instruction, reg_bank[1] = accumulation register used by add instruction

assign  leds    =   reg_bank[1]     ;

always_ff @(posedge(clk) or negedge(n_rst)) begin
    if (!n_rst) begin
        reg_bank[1] <=  8'd0    ;
        reg_bank[0] <=  8'd0    ;
    end
    else begin
        reg_bank[0] <=  lwi             ?
                        wave_data       :
                        product[14:7]   ;

        if (enable) begin
            reg_bank[1]  <= add             ?
                            sum_acc         :
                            reg_bank[1]     ;
        end
        else reg_bank[1] <= 8'b0            ;
    end
end

// ALU ------------------------------------------------------

assign  product     =   reg_bank[0] * $signed({imm[6],imm});
assign  sum_acc     =   reg_bank[1] + reg_bank[0]   ;
assign  sum_index   =   switches    + {imm[6],imm}  ;
                        
// Data Memory ----------------------------------------------

logic signed [7:0] data_mem[0:255] ;        

initial $readmemh("C:/Users/rawsh/university/EE_Y5/ELEC6234_Embedded/cw/code/project_v6/algo/noisy_waveform_wave.hex", data_mem)    ; 

assign  wave_data   =   data_mem[$unsigned(sum_index)] ;  

endmodule