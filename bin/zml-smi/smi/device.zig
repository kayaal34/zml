pub const Target = enum { cuda, rocm, oneapi, neuron, tpu };

pub const Device = struct {
    target: Target,
    remote: bool = false,
    name: ?[]const u8 = null,
    driver_version: ?[]const u8 = null,
    details: []const Detail = &.{},

    pub const Detail = struct {
        key: []const u8,
        label: []const u8,
        value: []const u8,
        in_title: bool = false,
    };
};

pub const Sample = union(Target) {
    cuda: Gpu,
    rocm: Gpu,
    oneapi: Gpu,
    neuron: Neuron,
    tpu: Tpu,

    pub fn init(target: Target) Sample {
        return switch (target) {
            inline else => |tag| @unionInit(Sample, @tagName(tag), .{}),
        };
    }

    /// Every GPU target. CSV columns and JSON keys follow the field order.
    pub const Gpu = struct {
        // Utilization
        util_percent: ?u64 = null,
        encoder_util_percent: ?u64 = null,
        decoder_util_percent: ?u64 = null,

        // Power & thermal
        power_mw: ?u64 = null,
        power_limit_mw: ?u64 = null,
        /// Degrees Celsius.
        temperature: ?u64 = null,
        fan_speed_percent: ?u64 = null,

        // Clocks
        clock_graphics_mhz: ?u64 = null,
        clock_sm_mhz: ?u64 = null,
        clock_soc_mhz: ?u64 = null,
        clock_mem_mhz: ?u64 = null,
        clock_graphics_max_mhz: ?u64 = null,
        clock_mem_max_mhz: ?u64 = null,

        // Memory
        mem_used_bytes: ?u64 = null,
        mem_total_bytes: ?u64 = null,
        /// Bits.
        mem_bus_width: ?u64 = null,

        // PCIe
        pcie_tx_kbps: ?u64 = null,
        pcie_rx_kbps: ?u64 = null,
        pcie_bandwidth_mbps: ?u64 = null,
        pcie_link_gen: ?u64 = null,
        pcie_link_width: ?u64 = null,
    };

    pub const Neuron = struct {
        util_percent: ?u64 = null,
        mem_used_bytes: ?u64 = null,
        mem_total_bytes: ?u64 = null,

        // Per-core HBM breakdown (bytes)
        nc_tensors: ?u64 = null,
        nc_constants: ?u64 = null,
        nc_model_code: ?u64 = null,
        nc_shared_scratchpad: ?u64 = null,
        nc_nonshared_scratchpad: ?u64 = null,
        nc_runtime: ?u64 = null,
        nc_driver: ?u64 = null,
        nc_dma_rings: ?u64 = null,
        nc_collectives: ?u64 = null,
        nc_notifications: ?u64 = null,
        nc_uncategorized: ?u64 = null,
    };

    pub const Tpu = struct {
        util_percent: ?u64 = null,
        mem_used_bytes: ?u64 = null,
        mem_total_bytes: ?u64 = null,
    };
};
