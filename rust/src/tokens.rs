pub mod spacing {
    pub const X1: f32 = 4.0;
    pub const X2: f32 = 8.0;
    pub const X3: f32 = 12.0;
    pub const X4: f32 = 16.0;
    pub const X5: f32 = 20.0;
    pub const X6: f32 = 24.0;
    pub const X8: f32 = 32.0;
    pub const X10: f32 = 40.0;
    pub const X12: f32 = 48.0;
}

pub mod radius {
    pub const SM: f32 = 8.0;
    pub const MD: f32 = 12.0;
    pub const LG: f32 = 16.0;
    pub const XL: f32 = 24.0;
}

pub mod hit_region {
    pub const POINTER: f32 = 28.0;
    pub const POINTER_MINIMUM_VISUAL: f32 = 20.0;
    pub const TOUCH: f32 = 44.0;
    pub const TOUCH_MINIMUM_VISUAL: f32 = 28.0;
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn spacing_scale() {
        let scale = [
            spacing::X1,
            spacing::X2,
            spacing::X3,
            spacing::X4,
            spacing::X5,
            spacing::X6,
            spacing::X8,
            spacing::X10,
            spacing::X12,
        ];
        assert_eq!(scale, [4.0, 8.0, 12.0, 16.0, 20.0, 24.0, 32.0, 40.0, 48.0]);
    }

    #[test]
    fn radius_scale() {
        assert_eq!([radius::SM, radius::MD, radius::LG, radius::XL], [8.0, 12.0, 16.0, 24.0]);
    }

    #[test]
    fn hit_regions() {
        assert_eq!([hit_region::POINTER, hit_region::POINTER_MINIMUM_VISUAL], [28.0, 20.0]);
        assert_eq!([hit_region::TOUCH, hit_region::TOUCH_MINIMUM_VISUAL], [44.0, 28.0]);
    }
}
