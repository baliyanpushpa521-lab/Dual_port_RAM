// Code your testbench here
// or browse Examples

`timescale 1ns/1ps

module tb_ram;

    // Testbench signals
    reg write_clk;
    reg read_clk;

    reg write_en;
    reg [7:0] write_addr;
    reg [31:0] write_data;

    reg read_en;
    reg [7:0] read_addr;

    wire [31:0] read_data;

    integer i;
    integer error_count;
    reg [31:0] expected_data;

    // Instantiate DUT
    ram_top dut (
        .write_clk  (write_clk),
        .write_en   (write_en),
        .write_addr (write_addr),
        .write_data (write_data),

        .read_clk   (read_clk),
        .read_en    (read_en),
        .read_addr  (read_addr),

        .read_data  (read_data)
    );

    // Write clock: 10 ns period
    initial begin
        write_clk = 0;
        forever #5 write_clk = ~write_clk;
    end

    // Read clock: 14 ns period
    initial begin
        read_clk = 0;
        forever #7 read_clk = ~read_clk;
    end

    // Main test sequence
    initial begin

        // Initialize signals
        write_en   = 0;
        write_addr = 0;
        write_data = 0;

        read_en    = 0;
        read_addr  = 0;

        error_count = 0;

        $dumpfile("ram_waveform.vcd");
        $dumpvars(0, tb_ram);

        // --------------------------------
        // STEP 1: WRITE TO ALL 256 LOCATIONS
        // --------------------------------

        $display("--------------------------------");
        $display("STARTING RAM WRITE OPERATION");
        $display("--------------------------------");

        write_en = 1;

        for (i = 0; i < 256; i = i + 1) begin

            @(negedge write_clk);

            write_addr = i;
            write_data = i;

        end

        // Disable writing after all locations
        @(negedge write_clk);
        write_en = 0;

        $display("WRITE COMPLETE: 256 locations written");

        // --------------------------------
        // STEP 2: READ ALL 256 LOCATIONS
        // --------------------------------

        $display("--------------------------------");
        $display("STARTING RAM READ OPERATION");
        $display("--------------------------------");

        read_en = 1;

        for (i = 0; i < 256; i = i + 1) begin

            @(negedge read_clk);

            read_addr = i;
            expected_data = i;

            // Wait for active read clock edge
            @(posedge read_clk);

            // Allow nonblocking assignment to update
            #1;

            // --------------------------------
            // STEP 3: COMPARE EXPECTED AND ACTUAL
            // --------------------------------

            if (read_data !== expected_data) begin

                error_count = error_count + 1;

                $display("ERROR: Address=%0d Expected=%h Received=%h",
                         i, expected_data, read_data);

            end
            else begin

                $display("PASS: Address=%0d Data=%h",
                         i, read_data);

            end

        end

        read_en = 0;

        // --------------------------------
        // STEP 4: FINAL REPORT
        // --------------------------------

        $display("");
        $display("--------------------------------");
        $display("       MEMORY TEST COMPLETE");
        $display("--------------------------------");

        $display("Addresses tested : 256");
        $display("Errors           : %0d", error_count);

        if (error_count == 0)
            $display("RESULT           : PASS");
        else
            $display("RESULT           : FAIL");

        $display("--------------------------------");

        #10;
        $finish;

    end

endmodule
