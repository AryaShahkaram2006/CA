`timescale 1ns/1ns

module tb_controller_alu_wave;

    // Inputs
    reg clk;
    reg reset;
    reg mode;
    reg wr;
    reg [3:0] address_in;
    reg signed [7:0] data_in;
    reg [2:0] opcode;

    // Outputs
    wire signed [7:0] A;
    wire signed [7:0] B;
    wire signed [7:0] alu_result;
    wire signed [7:0] ram_out;

    // Instantiate Controller
    controller controller_inst (
        .data_in(data_in),
        .address_in(address_in),
        .clk(clk),
        .opcode(opcode),
        .mode(mode),
        .wr(wr),
        .reset(reset),
        .A(A),
        .B(B)
    );

    // Instantiate Memory
    memory ram_inst (
        .data_in(data_in),
        .address_in(address_in),
        .wr(wr),
        .clk(clk),
        .reset(reset),
        .data_out(ram_out)
    );

    // Instantiate ALU
    alu alu_inst (
        .a(A),
        .b(B),
        .opcode(opcode),
        .out(alu_result)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk; // 10ns period

    // Waveform setup
    initial begin
        $dumpfile("waveform.vcd"); // نام فایل Wave
        $dumpvars(0, tb_controller_alu_wave); // همه سیگنال‌ها
    end

    initial begin
        // Reset
        reset = 1;
        wr = 0;
        mode = 0;
        address_in = 0;
        data_in = 0;
        opcode = 3'd0;
        #10;
        reset = 0;

        // =========================
        // Write to RAM
        // =========================
        mode = 1;   // write mode
        wr = 1;

        // Write 5 to address 2
        address_in = 4'd2;
        data_in = 8'sd5;
        #10; 

        // Write 7 to address 8
        address_in = 4'd8;
        data_in = 8'sd7;
        #10;

        wr = 0;
        mode = 0;   // read mode

        // =========================
        // Read values to fill A and B
        // =========================
        // address 2 → A
        address_in = 4'd2;
        #10;

        // address 8 → B
        address_in = 4'd8;
        #10;

        // =========================
        // Execute ALU addition
        // =========================
        opcode = 3'd0; // sum
        #10;
        opcode = 3'd1;
        #10;

        $display("A = %d, B = %d, ALU Result = %d", A, B, alu_result);
        #60;
        $stop;
    end

endmodule


