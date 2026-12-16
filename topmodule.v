// Code your design here
`include "ram_dp.v"
module ram_top (
    input wire write_clk,
    input wire write_en,
    input wire [7:0] write_addr,
    input wire [31:0] write_data,

    input wire read_clk,
    input wire read_en,
    input wire [7:0] read_addr,

    output wire [31:0] read_data
);

    // Instantiate the RAM provided in the repository
    ram_dp #(
        .DataWidth  (32),
        .DataDepth  (256),
        .AddrWidth  (8),
        .MaskEnable (0),
        .InitCount  (0),
        .VendorImpl ("")
    ) ram_inst (

        // Write port (Port A)
        .write_clk  (write_clk),
        .write_en   (write_en),
        .write_addr (write_addr),
        .write_data (write_data),
        .write_mask (32'b0),

        // Read port (Port B)
        .read_clk   (read_clk),
        .read_en    (read_en),
        .read_addr  (read_addr),
        .read_data  (read_data)
    );

endmodule



always @(posedge read_clk) begin
    if(read_en == 1'b1) read_data <= mem[read_addr];
end

endmodule
