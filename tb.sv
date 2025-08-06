

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//                                                                                                             ////
//    FILE Name     :  tb.sv                                                                                   ////
//    Description   :  Its an test bench for DESKEW_Logic and concatenation it contains                        ////
//                      score board                                                                            ////
//                      Functional coverage                                                                    ////
//                                                                                                             ////
//                                                                                                             ////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ps
`include "rtl.sv"

module tb ();

  reg        clk_o;
  reg  [3:0] stream1_o;
  reg  [3:0] stream2_o;
  wire [7:0] stream_i;
  reg        reset_o;
  wire       aligned_i;
  reg  [3:0] stream1_queue[$];
  reg  [3:0] stream2_queue[$];
  reg  [7:0] o_stream;
  ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
  //               connecting DUT to Test bench                                                                    //
  //                                                                                                               //
  ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////

  rtl #(
      .WIDTH(4),
      .DEPTH(15)
  ) dut (
      .clk_i(clk_o),
      .reset_i(reset_o),
      .stream1_i(stream1_o),
      .stream2_i(stream2_o),
      .stream_o(stream_i),
      .aligned_o(aligned_i)
  );



  initial begin
    clk_o = 0;
  end

  always begin
    #5 clk_o = ~(clk_o);
  end

  //-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  //                                                               ScoreBoard LOGIC  self_check
  //
  //-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

  task automatic self_check(input logic [3:0] stream1, input logic [3:0] stream2,
                            output reg [7:0] out_stream);
    // Store values if they match 'hA
    if (stream1 == 4'hA) begin
      stream1_queue.push_back(stream1);
    end
    if (stream2 == 4'hA) begin
      stream2_queue.push_back(stream2);
    end
    if (stream1_queue.size > 1) begin
      stream1_queue.push_back(stream1);
    end
    if (stream2_queue.size > 1) begin
      stream2_queue.push_back(stream2);
    end

    // Only proceed if both queues have at least one 'A' value
    if (stream1_queue.size() > 1 && stream2_queue.size() > 1) begin
      if (stream1_queue.size() < stream2_queue.size()) begin
        o_stream <= {stream2_queue.pop_front(), stream1_queue.pop_front()};
      end else begin
        o_stream <= {stream1_queue.pop_front(), stream2_queue.pop_front()};
      end
      if (aligned_i) begin
        if (o_stream == stream_i) begin
          $display("SCOREBOARD TEST :: Test pass");
        end else begin
          $strobe("SCOREBOARD::test failed");
        end

      end
    end else begin
      o_stream = 'd0;
    end
  endtask


  //-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  //                                                               COVERAGE LOGIC
  //
  //-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

  covergroup deskew @(posedge clk_o);  // Trigger on clock if needed

    stream_1: coverpoint stream1_o {
      bins all_values[] = {[0 : 15]};  // Assuming 4-bit streams
    }

    stream_2: coverpoint stream2_o {bins all_values[] = {[0 : 15]};}

    output_stream: coverpoint stream_i {
      bins all_values[] = {[0 : 255]};  // Assuming concatenated 8-bit output
    }

    // Optional: Cross coverage to check combinations
    cross_streams : cross stream_1, stream_2;

  endgroup


  deskew deskew_cov;

  initial begin
    deskew_cov = new();
    deskew_cov.sample();
    stream1_and_stream2_sends_A();
    stream1_sends_A_first();
    stream2_sends_A_first();

  end
  always @(posedge clk_o) begin
    self_check(stream1_o, stream2_o, o_stream);
  end

  // ----------------------------------------------------------------------------------------------------------------------------------------------------------------------//
  //                                    
  //                                    Passing Stream of data to both Streams


  // ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
  //
  //                                      check 1 :: When Both streams Stream 1 and stream 2 are having 'hA on same clock cycle
  //
  // -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
  task stream1_and_stream2_sends_A();
    reset_o = 1;
      @(negedge clk_o) @(negedge clk_o) @(negedge clk_o) @(negedge clk_o) reset_o = 0;
        @(negedge clk_o) stream1_o = 'hA;        stream2_o = 'hA;
        @(negedge clk_o);
        repeat(14) begin
        @(negedge clk_o) stream1_o = $urandom; stream2_o = $urandom;
        end
      reset_o = 1;
      @(negedge clk_o);
      @(negedge clk_o);
  endtask
      //reset_o = 0;

      //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
      //
      //                                      check 2 :: When Stream 1 send 'hA  first after max of 2 clock cycle stream 2 sends 'hA
      //
      // -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
     task stream1_sends_A_first();
      reset_o = 1;
       stream1_o = 'h3;
      reset_o = 0;
      @(negedge clk_o);
       stream1_o = 'hA;
      @(negedge clk_o);
        stream2_o = 'hA;
        stream1_o = $urandom;
      repeat (14) begin
        @(negedge clk_o) stream1_o = $urandom; stream2_o = $urandom;
      end
      reset_o = 1;
      @(negedge clk_o);
     // @(negedge clk_o);
      reset_o = 0;
      //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
      //
      //                                      check 3 :: When Stream 2 send 'hA  first after max of 2 clock cycle stream 1 sends 'hA
      //
      // -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
      @(negedge clk_o) stream2_o = 'hA; stream1_o = 'h9;
      @(negedge clk_o) stream1_o =  'hA ;stream2_o = 'h8;
      @(negedge clk_o);
      repeat (14) begin
        @(negedge clk_o) stream1_o = $urandom; stream2_o = $urandom;
      end
      #200 $stop;
  end
      /*repeat (10) begin
        @(negedge clk_o) stream1_o = 'h0; stream2_o = 'hA;
        @(negedge clk_o) stream1_o = 'hA;  stream2_o = $urandom;
        @(negedge clk_o) stream1_o = 'hE;
        stream2_o = $urandom;stream1_o = $urandom;
        stream1_o = $urandom;stream1_o = 'hA;
        stream2_o = $urandom;stream1_o = $urandom;

      end*/
      //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
  endtask
      //                                      check 4 :: When Stream 1 and stream 2 send any random NUmbers
      //
      // -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
task stream2_sends_A_first();
      reset_o = 1;
      @(negedge clk_o) @(negedge clk_o) reset_o = 0;
      repeat (20) begin
        @(negedge clk_o) stream1_o = $urandom;
        @(negedge clk_o) stream2_o = $urandom;
      end
  endtask
      //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
      //
      //                                      check 5 :: When Stream 1 and stream 2 send all ones (stream = 1111 nd stream 2 = 11111
      //
      // -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
task both_streams_sending_ones();
      repeat (10) begin
        @(posedge clk_o) stream1_o = 'b1111;
        stream2_o = 'b1111;
      end
  endtask
      //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
      //
      //                                      check 6 :: When Stream 1 and stream 2 send all ZEROS (stream = 0000 nd stream 2 = 0000
      //
      // -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
task both_stream_send_zeros();
      repeat (10) begin
        @(posedge clk_o) stream1_o = 'b0000;
        stream2_o = 'b0000;
      end

    repeat (100) begin
      @(posedge clk_o) stream1_o = $urandom;
      @(posedge clk_o) stream2_o = $urandom;
    end
endtask
    //---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
    //
    //                                      check 7 :: When Stream 1 and stream 2 send any random NUmbers  with more than max skew
    //
    // -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------//
task stream1_and stream2_send_random_numbers;
    repeat (100) begin
      @(posedge clk_o) stream1_o = $urandom;
      @(posedge clk_o) @(posedge clk_o) stream2_o = $urandom;

      @(posedge clk_o);
      @(posedge clk_o);
    end
endtask
  // ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  // ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  // ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
endmodule

