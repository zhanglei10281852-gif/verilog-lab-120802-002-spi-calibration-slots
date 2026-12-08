`timescale 1ns / 1ps
module capture_tb;
    reg [0:0] reset;
    reg [0:0] slot_notice;
    reg [7:0] notice_id;
    reg [0:0] drdy;
    reg [7:0] sample_id;
    reg [0:0] miso_a;
    reg [0:0] miso_b;
    reg [0:0] request_valid;
    reg [1:0] request_kind;
    reg [7:0] request_id;
    reg [3:0] cal_gen;
    reg [15:0] payload;
    reg [0:0] take;
    reg [0:0] quiet;
    reg [7:0] quiet_ticks;
    reg [0:0] row_reset;
    reg [0:0] row_slot_notice;
    reg [7:0] row_notice_id;
    reg [0:0] row_drdy;
    reg [7:0] row_sample_id;
    reg [0:0] row_miso_a;
    reg [0:0] row_miso_b;
    reg [0:0] row_request_valid;
    reg [1:0] row_request_kind;
    reg [7:0] row_request_id;
    reg [3:0] row_cal_gen;
    reg [15:0] row_payload;
    reg [0:0] row_take;
    reg [0:0] row_quiet;
    reg [7:0] row_quiet_ticks;

    reg clk = 0;
    always #5 clk = ~clk;
    reg [1023:0] input_path;
    reg [1023:0] wave_path;
    integer trace;
    integer read_fields;
    integer timestamp_ns;
    integer previous_ns;
    integer rows;

    always @(slot_notice) begin
        #0.001;
        $display("raw group=0 ns=%0d slot_notice=%0d notice_id=%0d", $time, slot_notice, notice_id);
    end
    always @(drdy) begin
        #0.001;
        $display("raw group=1 ns=%0d drdy=%0d sample_id=%0d", $time, drdy, sample_id);
    end
    always @(miso_a or miso_b) begin
        #0.001;
        $display("raw group=2 ns=%0d miso_a=%0d miso_b=%0d", $time, miso_a, miso_b);
    end
    always @(request_valid) begin
        #0.001;
        $display("raw group=3 ns=%0d request_valid=%0d request_kind=%0d request_id=%0d cal_gen=%0d", $time, request_valid, request_kind, request_id, cal_gen);
    end
    always @(reset or take) begin
        #0.001;
        $display("raw group=4 ns=%0d reset=%0d take=%0d", $time, reset, take);
    end

    initial begin
        reset = 0;
        slot_notice = 0;
        notice_id = 0;
        drdy = 0;
        sample_id = 0;
        miso_a = 0;
        miso_b = 0;
        request_valid = 0;
        request_kind = 0;
        request_id = 0;
        cal_gen = 0;
        payload = 0;
        take = 0;
        quiet = 0;
        quiet_ticks = 0;
        rows = 0;
        previous_ns = 0;
        if (!$value$plusargs("input=%s", input_path) || !$value$plusargs("wave=%s", wave_path))
            $finish_and_return(2);
        trace = $fopen(input_path, "r");
        if (trace == 0)
            $finish_and_return(3);
        $dumpfile(wave_path);
        $dumpvars(0, capture_tb);
        while (!$feof(trace)) begin
            read_fields = $fscanf(trace, "%d %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h", timestamp_ns,
                       row_reset,
                       row_slot_notice,
                       row_notice_id,
                       row_drdy,
                       row_sample_id,
                       row_miso_a,
                       row_miso_b,
                       row_request_valid,
                       row_request_kind,
                       row_request_id,
                       row_cal_gen,
                       row_payload,
                       row_take,
                       row_quiet,
                       row_quiet_ticks);
            if (read_fields == 16) begin
                if (timestamp_ns < previous_ns)
                    $finish_and_return(4);
                #(timestamp_ns - previous_ns);
                previous_ns = timestamp_ns;
            reset = row_reset;
            slot_notice = row_slot_notice;
            notice_id = row_notice_id;
            drdy = row_drdy;
            sample_id = row_sample_id;
            miso_a = row_miso_a;
            miso_b = row_miso_b;
            request_valid = row_request_valid;
            request_kind = row_request_kind;
            request_id = row_request_id;
            cal_gen = row_cal_gen;
            payload = row_payload;
            take = row_take;
            quiet = row_quiet;
            quiet_ticks = row_quiet_ticks;
                rows = rows + 1;
            end else if (!$feof(trace))
                $finish_and_return(5);
        end
        $fclose(trace);
        if (rows == 0)
            $finish_and_return(6);
        #40;
        $display("capture_rows=%0d last_input_ns=%0d", rows, previous_ns);
        $finish;
    end
endmodule
