// Testbench for NISC processor implementing Gaussian smoothing
`timescale 1ns/1ps

module nisc_processor_tb();
    // Signals declaration
    logic           clk;
    logic           n_rst;
    logic           enable;
    logic   [7:0]   switches;
    logic   [7:0]   leds;
    
    // Instantiate the design under test
    nisc_processor dut (
        .clk        (clk),
        .n_rst      (n_rst),
        .enable     (enable),
        .switches   (switches),
        .leds       (leds)
    );
    
    // Clock generation (10MHz)
    always begin
        #50 clk = ~clk;
    end
    
    // Stimulus and monitoring
    initial begin
        // Initialize signals
        clk = 0;
        n_rst = 0;
        enable = 0;
        switches = 8'h00;
        
        // Apply reset
        #100;
        n_rst = 1;
        #100;
        
        // Test Case 1: Index i = 10
        $display("Test Case 1: Index i = 10");
        switches = 8'd10;    // Set index to 10
        #100;
        enable = 1;          // Trigger calculation
        
        // Wait for computation to complete (enough cycles for all instructions)
        #3000;
        $display("Output for Index 10: %d", $signed(leds));
        
        // Deassert enable to prepare for next index
        enable = 0;
        #500;
        
        // Test Case 2: Index i = 50
        $display("Test Case 2: Index i = 50");
        switches = 8'd50;    // Set index to 50
        #100;
        enable = 1;          // Trigger calculation
        
        // Wait for computation to complete
        #3000;
        $display("Output for Index 50: %d", $signed(leds));
        
        // Deassert enable to prepare for next index
        enable = 0;
        #500;
        
        // Test Case 3: Index i = 100
        $display("Test Case 3: Index i = 100");
        switches = 8'd100;   // Set index to 100
        #100;
        enable = 1;          // Trigger calculation
        
        // Wait for computation to complete
        #3000;
        $display("Output for Index 100: %d", $signed(leds));
        
        // Deassert enable to prepare for next index
        enable = 0;
        #500;
        
        // Test Case 4: Index i = 200
        $display("Test Case 4: Index i = 200");
        switches = 8'd200;   // Set index to 200
        #100;
        enable = 1;          // Trigger calculation
        
        // Wait for computation to complete
        #3000;
        $display("Output for Index 200: %d", $signed(leds));
        
        // Test reset during operation
        $display("Test Case 5: Testing reset during operation");
        switches = 8'd150;   // Set index to 150
        enable = 1;          // Start calculation
        #1000;
        n_rst = 0;           // Assert reset
        #100;
        n_rst = 1;           // Deassert reset
        #100;
        $display("After reset, leds should be reset: %d", $signed(leds));
        
        // End simulation
        #100;
        $display("Testbench completed");
        $stop;
    end
    
    // Monitor changes
    always @(leds) begin
        $display("Time: %0t, LEDs changed to: %d", $time, $signed(leds));
    end
    
    // File path issue note for simulation
    initial begin
        $display("NOTE: For simulation to work correctly, the file paths in the design must be correct.");
        $display("Update memory initialization paths if needed before running simulation.");
    end
endmodule