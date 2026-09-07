# Offline baseline: 50 MHz is assumed from the reference RTL comments.
# Verify the actual oscillator and board revision before programming hardware.
create_clock -name sys_clk -period 20.000 -waveform {0.000 10.000} [get_ports {sys_clk}]

# Keys and reset are asynchronous board inputs. Do not invent synchronous
# input/output delays or blanket false paths to hide incomplete I/O timing.
