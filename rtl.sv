/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//  File Name   :: rtl.sv                                                                                                                                                                    //
//                                                                                                                                                                                              //
//                                                                                                                                                                                              //
//  INPUTS      :: stream1_i ,stream2_i ,clk_i                                                                                                                                                  //
//  OUTPUT      :: stream_o ,alligned_o                                                                                                                                                         //
//  Description :: The Design should monitor i_stream1 and i_stream2 continuosly For 'hA. When A appers on both Stream, The design Should concatinating .                                       //
//                 The stream that detect A first will be placed on LSB of o_stream.                                                                                                            //
//                                                                                                                                                                                              //
//                                                                                                                                                                                              //
//                                                                                                                                                                                              //
//                                                                                                                                                                                              //
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module rtl #(
    parameter int WIDTH = 4,
    parameter int DEPTH = 15
) (
    input            clk_i,
    input            reset_i,
    input      [3:0] stream1_i,
    input      [3:0] stream2_i,
    output reg       aligned_o,
    output reg [7:0] stream_o
);

  logic [WIDTH-1:0] mem_stream1[0:DEPTH-1];
  logic [WIDTH-1:0] mem_stream2[0:DEPTH-1];
  int min_count;

  reg [3:0] count_stream1;
  reg [3:0] count_stream2;
  reg [3:0] index_value;

  reg stream1_detected;
  reg stream2_detected;
  reg [1:0] first_detected_stream; // 0 = none, 1 = stream1, 2 = stream2

  always_ff @(posedge clk_i) begin
    if (reset_i) begin
      count_stream1        <= 0;
      count_stream2        <= 0;
      stream1_detected     <= 0;
      stream2_detected     <= 0;
      aligned_o            <= 0;
      index_value          <= 0;
      first_detected_stream <= 0;
      stream_o             <= 0;
      for (int i = 0; i < DEPTH; i++) begin
        mem_stream1[i] <= 0;
        mem_stream2[i] <= 0;
      end
    end else begin
      // --- Stream 1 detection and storage ---
      if (!stream1_detected && stream1_i == 'hA) begin
        stream1_detected <= 1;
        if (!stream2_detected) first_detected_stream <= 1;
        mem_stream1[count_stream1] <= stream1_i;
        count_stream1 <= count_stream1 + 1;
      end else if (stream1_detected) begin
        mem_stream1[count_stream1] <= stream1_i;
        count_stream1 <= count_stream1 + 1;
      end

      // --- Stream 2 detection and storage ---
      if (!stream2_detected && stream2_i == 'hA) begin
        stream2_detected <= 1;
        if (!stream1_detected) first_detected_stream <= 2;
        mem_stream2[count_stream2] <= stream2_i;
        count_stream2 <= count_stream2 + 1;
      end else if (stream2_detected) begin
        mem_stream2[count_stream2] <= stream2_i;
        count_stream2 <= count_stream2 + 1;
      end

      // --- Concatenation logic once both streams detected ---
      if (stream1_detected && stream2_detected) begin
        aligned_o <= 1;

        min_count = (count_stream1 < count_stream2) ? count_stream1 : count_stream2;

        if (index_value < min_count) begin
          case (first_detected_stream)
            1: stream_o <= {mem_stream2[index_value], mem_stream1[index_value]}; // stream1 first → LSB
            2: stream_o <= {mem_stream1[index_value], mem_stream2[index_value]}; // stream2 first → LSB
            default: stream_o <= 8'h00;
          endcase
          index_value <= index_value + 1;
        end
      end else begin
        aligned_o <= 0;
      end
    end
  end
endmodule







/*module rtl #(
    parameter int WIDTH = 4,
    parameter int DEPTH = 15
) (
    input            clk_i,
    input            reset_i,
    input      [3:0] stream1_i,
    input      [3:0] stream2_i,
    output reg       aligned_o,
    output reg [7:0] stream_o
);

  logic [WIDTH-1:0] mem_stream1[0:DEPTH-1];
  logic [WIDTH-1:0] mem_stream2[0:DEPTH-1];

  reg [3:0] count_stream1;
  reg [3:0] count_stream2;
  reg [3:0] index_value;
  reg stream1_detect_bit;
  reg stream2_detect_bit;

  always @(posedge clk_i) begin
    //                                Reset state
    if (reset_i) begin
      index_value        <= 0;
      count_stream1      <= 0;
      count_stream2      <= 0;
      stream1_detect_bit <= 0;
      stream2_detect_bit <= 0;
      aligned_o          <= 0;
      for (int i = 0; i < DEPTH; i++) begin
        mem_stream1[i] <= 0;
        mem_stream2[i] <= 0;
      end
    end  //                                Reset Realased
    else begin
      // Stream 1 and stream 2 starts finding 'hA in inputs streams !!!
      if (stream1_i == 'hA) begin
        stream1_detect_bit <= 1;
      end
      if (stream2_i == 'hA) begin
        stream2_detect_bit <= 1;
      end
      if (stream1_detect_bit) begin
        mem_stream1[count_stream1] <= stream1_i;
        count_stream1 <= count_stream1 + 1;
      end

      if (stream2_detect_bit) begin
        mem_stream2[count_stream2] <= stream2_i;
        count_stream2 <= count_stream2 + 1;
      end
      // Both streams Detected 'hA concatinating
      if (stream1_detect_bit && stream2_detect_bit) begin
        aligned_o <= 1;
        if (count_stream1 < count_stream2) begin
          for (int i = index_value; i < count_stream1; i++) begin
            stream_o <= {mem_stream2[i], mem_stream1[i]};
            index_value <= i;
          end
        end else if (count_stream1 > count_stream2) begin
          for (int i = index_value; i < count_stream2; i++) begin
            stream_o <= {mem_stream1[i], mem_stream2[i]};
            index_value <= i;
          end
        end else begin
          for (int i = index_value; i < count_stream1; i++) begin
            stream_o <= {mem_stream1[i], mem_stream2[i]};
            index_value <= i;
          end
        end
      end else begin
        aligned_o <= 0;
      end
    end
  end
endmodule
*/
