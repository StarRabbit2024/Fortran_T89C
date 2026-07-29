module t89c
    use, intrinsic :: iso_fortran_env, only: dp => real64
    use igrf_t89c
    implicit none

    ! T89经验拟合参数
    real(dp), parameter :: PARAM(30, 7) = reshape([ &
        ! IOPT = 1  (Kp = 0,0+)
        -116.53_dp, -10719.0_dp, 42.375_dp, 59.753_dp, -11363.0_dp, 1.7844_dp, 30.268_dp, &
        -0.035372_dp, -0.066832_dp, 0.016456_dp, -1.3024_dp, 0.0016529_dp, 0.0020293_dp, &
        20.289_dp, -0.025203_dp, 224.91_dp, -9234.8_dp, 22.788_dp, 7.8813_dp, 1.8362_dp, &
        -0.27228_dp, 8.8184_dp, 2.8714_dp, 14.468_dp, 32.177_dp, 0.01_dp, 0.0_dp, &
        7.0459_dp, 4.0_dp, 20.0_dp, &
        ! IOPT = 2  (Kp = 1-,1,1+)
        -55.553_dp, -13198.0_dp, 60.647_dp, 61.072_dp, -16064.0_dp, 2.2534_dp, 34.407_dp, &
        -0.038887_dp, -0.094571_dp, 0.027154_dp, -1.3901_dp, 0.0013460_dp, 0.0013238_dp, &
        23.005_dp, -0.030565_dp, 55.047_dp, -3875.7_dp, 20.178_dp, 7.9693_dp, 1.4575_dp, &
        0.89471_dp, 9.4039_dp, 3.5215_dp, 14.474_dp, 36.555_dp, 0.01_dp, 0.0_dp, &
        7.0787_dp, 4.0_dp, 20.0_dp, &
        ! IOPT = 3  (Kp = 2-,2,2+)
        -101.34_dp, -13480.0_dp, 111.35_dp, 12.386_dp, -24699.0_dp, 2.6459_dp, 38.948_dp, &
        -0.034080_dp, -0.12404_dp, 0.029702_dp, -1.4052_dp, 0.0012103_dp, 0.0016381_dp, &
        24.49_dp, -0.037705_dp, -298.32_dp, 4400.9_dp, 18.692_dp, 7.9064_dp, 1.3047_dp, &
        2.4541_dp, 9.7012_dp, 7.1624_dp, 14.288_dp, 33.822_dp, 0.01_dp, 0.0_dp, &
        6.7442_dp, 4.0_dp, 20.0_dp, &
        ! IOPT = 4  (Kp = 3-,3,3+)
        -181.69_dp, -12320.0_dp, 173.79_dp, -96.664_dp, -39051.0_dp, 3.2633_dp, 44.968_dp, &
        -0.046377_dp, -0.16686_dp, 0.048298_dp, -1.5473_dp, 0.0010277_dp, 0.0031632_dp, &
        27.341_dp, -0.050655_dp, -514.10_dp, 12482.0_dp, 16.257_dp, 8.5834_dp, 1.0194_dp, &
        3.6148_dp, 8.6042_dp, 5.5057_dp, 13.778_dp, 32.373_dp, 0.01_dp, 0.0_dp, &
        7.3195_dp, 4.0_dp, 20.0_dp, &
        ! IOPT = 5  (Kp = 4-,4,4+)
        -436.54_dp, -9001.0_dp, 323.66_dp, -410.08_dp, -50340.0_dp, 3.9932_dp, 58.524_dp, &
        -0.038519_dp, -0.26822_dp, 0.074528_dp, -1.4268_dp, -0.0010985_dp, 0.0096613_dp, &
        27.557_dp, -0.056522_dp, -867.03_dp, 20652.0_dp, 14.101_dp, 8.3501_dp, 0.72996_dp, &
        3.8149_dp, 9.2908_dp, 6.4674_dp, 13.729_dp, 28.353_dp, 0.01_dp, 0.0_dp, &
        7.4237_dp, 4.0_dp, 20.0_dp, &
        ! IOPT = 6  (Kp = 5-,5,5+)
        -707.77_dp, -4471.9_dp, 432.81_dp, -435.51_dp, -60400.0_dp, 4.6229_dp, 68.178_dp, &
        -0.088245_dp, -0.21002_dp, 0.11846_dp, -2.6711_dp, 0.0022305_dp, 0.010910_dp, &
        27.547_dp, -0.054080_dp, -424.23_dp, 1100.2_dp, 13.954_dp, 7.5337_dp, 0.89714_dp, &
        3.7813_dp, 8.2945_dp, 5.174_dp, 14.213_dp, 25.237_dp, 0.01_dp, 0.0_dp, &
        7.0037_dp, 4.0_dp, 20.0_dp, &
        ! IOPT = 7  (Kp >= 6-)
        -1190.4_dp, 2749.9_dp, 742.56_dp, -1110.3_dp, -77193.0_dp, 7.6727_dp, 102.05_dp, &
        -0.096015_dp, -0.74507_dp, 0.11214_dp, -1.3614_dp, 0.0015157_dp, 0.022283_dp, &
        23.164_dp, -0.074146_dp, -2219.1_dp, 48253.0_dp, 12.714_dp, 7.6777_dp, 0.57138_dp, &
        2.9633_dp, 9.3909_dp, 9.7263_dp, 11.123_dp, 21.558_dp, 0.01_dp, 0.0_dp, &
    4.4518_dp, 4.0_dp, 20.0_dp ], [30, 7])

    ! 时间参数（精简版，只保留天文计算所需）
    type :: datetime
        integer  :: year            ! 四位年份，如 2025
        integer  :: doy             ! 年积日 1-366
        integer  :: hour = 0
        integer  :: minute = 0
    end type datetime

    ! IGRF-14 2025.0 偶极子一阶系数（用于确定偶极轴方向）
    real(dp), parameter :: G10 = 29350.0_dp
    real(dp), parameter :: G11 = -1410.3_dp
    real(dp), parameter :: H11 = 4545.5_dp

    real(dp), parameter :: rad = pi / 180.0_dp          ! 弧度换算系数
    real(dp), parameter :: RE = 6371.2d3

    ! 环电流_固定常数
    real(dp), parameter :: A02 = 25.0_dp
    real(dp), parameter :: HA02 = 0.5_dp * A02

    ! 尾电流_固定几何常数
    real(dp), parameter :: XLW2  = 170.0_dp
    real(dp), parameter :: XLD2  = 40.0_dp
    real(dp), parameter :: XD    = 0.0_dp

    ! 闭合电流_固定常数
    real(dp), parameter :: SXC   = 4.0_dp   ! 闭合电流 X 方向中心
    real(dp), parameter :: XLWC2 = 50.0_dp  ! 闭合电流 X 方向尺度平方
    real(dp), parameter :: RT    = 30.0_dp  ! 闭合电流层 Z 方向偏移距离

contains

    pure subroutine get_GSW(nowtime, solar_wind, trun_matrix, sps, cps)
        implicit none
        type(datetime), intent(in) :: nowtime           ! 年份1901~2099
        real(dp), intent(in) :: solar_wind(3)
        real(dp), intent(out) :: trun_matrix(3,3)
        real(dp), intent(out) :: sps                    ! sin(ψ)，地磁倾角正弦
        real(dp), intent(out) :: cps                    ! cos(ψ)，地磁倾角余弦

        !===== 1. 时间量 =====
        real(dp) :: fday          ! 日内小数天数 [0,1)，= (hour*3600 + minute*60 + sec)/86400
        real(dp) :: dj            ! 从1900年1月1日0时起算的儒略日
        real(dp) :: tt            ! 儒略世纪数，= dj / 36525.0

        !===== 2. 地球自转相位 =====
        real(dp) :: gst           ! 格林尼治平恒星时 (Greenwich Mean Sidereal Time)，弧度
        real(dp) :: cgst, sgst    ! cos(gst), sin(gst)，用于 GEO↔GEI 旋转

        !===== 3. 太阳位置（黄道坐标） =====
        real(dp) :: vl            ! 太阳平黄经 (Mean Longitude)，度
        real(dp) :: g             ! 太阳平近点角 (Mean Anomaly)，弧度
        real(dp) :: slong         ! 修正后的太阳真黄经，弧度（含中心差修正）
        real(dp) :: slp           ! 光行差修正后的太阳黄经，弧度
        real(dp) :: obliq         ! 黄赤交角 (Obliquity of Ecliptic)，弧度
        real(dp) :: sob           ! sin(obliq)
        real(dp) :: sind          ! sin(sdec) 中间量
        real(dp) :: cosd          ! cos(sdec) 中间量
        real(dp) :: sc            ! tan(sdec) 中间量
        real(dp) :: sdec          ! 太阳赤纬 (Declination)，弧度
        real(dp) :: srasn         ! 太阳赤经 (Right Ascension)，弧度

        !===== 4. GSE 坐标系基向量（在 GEI 中的分量） =====
        real(dp) :: s1, s2, s3    ! EXGSE：指向太阳的单位向量
        real(dp) :: dz1, dz2, dz3 ! EZGSE：垂直于黄道面、指向北的单位向量
        real(dp) :: dy1, dy2, dy3 ! EYGSE = EZGSE × EXGSE，完成右手系

        !===== 5. GSW 坐标系 X 轴（在 GEI 中的分量） =====
        real(dp) :: dx1, dx2, dx3   ! 太阳风来流方向的单位向量（GSE 中）
        real(dp) :: vsw             ! 太阳风速度模长
        real(dp) :: x1, x2, x3      ! EXGSW：反平行于太阳风来流的单位向量（GEI 中）

        !===== 6. 地磁偶极轴方向 =====
        real(dp) :: sq                  ! g₁₁² + h₁₁²，偶极子水平分量平方和
        real(dp) :: sqq                 ! √(sq)，偶极子水平分量模
        real(dp) :: sqr                 ! √(g₁₀² + sq)，总偶极矩模
        real(dp) :: sl0, cl0            ! 偶极子在 GEO 中的经度方向：sin(λ₀), cos(λ₀)
        real(dp) :: st0, ct0            ! 偶极子偏离自转轴：sin(θ₀), cos(θ₀)
        real(dp) :: stcl, stsl          ! st0*cl0, st0*sl0，GEO 中偶极子 XY 分量
        real(dp) :: ctsl, ctcl          ! ct0*sl0, ct0*cl0，GEO 中偶极子投影辅助量
        real(dp) :: dip1, dip2, dip3    ! 偶极轴单位向量在 GEI 中的三分量

        !===== 7. GSW 坐标系 Y/Z 轴（在 GEI 中的分量） =====
        real(dp) :: y1, y2, y3      ! EYGSW：= 偶极轴 × EXGSW，归一化后
        real(dp) :: ynorm           ! EYGSW 的模长（归一化前）
        real(dp) :: z1, z2, z3      ! EZGSW：= EXGSW × EYGSW，自然单位化
        integer  :: year

        ! 安全截断年份范围（原算法限制 1901-2099）
        year = nowtime%year
        if (year < 1901) then
            year = 1901
        end if
        if (year > 2099) then
            year = 2099
        end if

        ! 1. 儒略日
        fday = real(nowtime%hour*3600 + nowtime%minute*60, dp)/86400.0_dp
        dj   = 365.0_dp * (year - 1900) + (year - 1901) / 4 + nowtime%doy - 0.5_dp + fday
        tt   = dj / 36525.0_dp

        ! 2. 格林尼治平恒星时 GST
        gst = mod(279.690983_dp + 0.9856473354_dp * dj + 360.0_dp * fday + 180.0_dp, 360.0_dp)
        gst = gst * rad
        cgst = cos(gst);  sgst = sin(gst)

        ! 3. 太阳位置 (GEI)
        vl = mod(279.696678_dp + 0.9856473354_dp * dj, 360.0_dp)
        g  = mod(358.475845_dp + 0.985600267_dp * dj, 360.0_dp) * rad
        slong = (vl + (1.91946_dp - 0.004789_dp * tt) * sin(g) + 0.020094_dp * sin(2.0_dp * g)) * rad
        if (slong > 2.0_dp * pi) slong = slong - 2.0_dp * pi
        if (slong < 0.0_dp)     slong = slong + 2.0_dp * pi

        obliq = (23.45229_dp - 0.0130125_dp * tt) * rad                 
        sob   = sin(obliq)
        slp   = slong - 9.924e-5_dp                     ! 光行差修正

        sind  = sob * sin(slp)
        cosd  = sqrt(1.0_dp - sind**2)
        sc    = sind / cosd
        sdec  = atan(sc)
        srasn = pi - atan2(cos(obliq) / sob * sc, -cos(slp) / cosd)

        ! 4. GSE 基向量 (GEI 中)
        s1  = cos(srasn) * cos(sdec)
        s2  = sin(srasn) * cos(sdec)
        s3  = sin(sdec)

        dz1 = 0.0_dp
        dz2 = -sob
        dz3 = cos(obliq)

        dy1 = dz2 * s3 - dz3 * s2
        dy2 = dz3 * s1 - dz1 * s3
        dy3 = dz1 * s2 - dz2 * s1

        ! 5. GSW X 轴 = 太阳风反方向 (GEI 中)
        vsw  = sqrt(solar_wind(1)**2 + solar_wind(2)**2 + solar_wind(3)**2)
        dx1  = -solar_wind(1) / vsw
        dx2  = -solar_wind(2) / vsw
        dx3  = -solar_wind(3) / vsw

        x1   = dx1 * s1 + dx2 * dy1 + dx3 * dz1
        x2   = dx1 * s2 + dx2 * dy2 + dx3 * dz2
        x3   = dx1 * s3 + dx2 * dy3 + dx3 * dz3

        ! 6. 地磁偶极轴 (GEI 中)
        sq   = G11**2 + H11**2
        sqq  = sqrt(sq)
        sqr  = sqrt(G10**2 + sq)

        sl0  = -H11 / sqq
        cl0  = -G11 / sqq
        st0  = sqq / sqr
        ct0  = G10 / sqr

        stcl = st0 * cl0;  stsl = st0 * sl0
        ctsl = ct0 * sl0;  ctcl = ct0 * cl0

        dip1 = stcl * cgst - stsl * sgst
        dip2 = stcl * sgst + stsl * cgst
        dip3 = ct0

        ! 7. GSW Y 轴 = 偶极 × X，归一化
        y1   = dip2 * x3 - dip3 * x2
        y2   = dip3 * x1 - dip1 * x3
        y3   = dip1 * x2 - dip2 * x1
        ynorm = sqrt(y1**2 + y2**2 + y3**2)
        y1   = y1 / ynorm;  y2 = y2 / ynorm;  y3 = y3 / ynorm

        ! 8. GSW Z 轴 = X × Y
        z1   = x2 * y3 - x3 * y2
        z2   = x3 * y1 - x1 * y3
        z3   = x1 * y2 - x2 * y1

        ! 9. GEO → GSW 旋转矩阵
        trun_matrix(1,1) = x1 * cgst + x2 * sgst
        trun_matrix(1,2) = -x1 * sgst + x2 * cgst
        trun_matrix(1,3) = x3
        trun_matrix(2,1) = y1 * cgst + y2 * sgst
        trun_matrix(2,2) = -y1 * sgst + y2 * cgst
        trun_matrix(2,3) = y3
        trun_matrix(3,1) = z1 * cgst + z2 * sgst
        trun_matrix(3,2) = -z1 * sgst + z2 * cgst
        trun_matrix(3,3) = z3

        sps = dip1 * s1 + dip2 * s2 + dip3 * s3
        cps = sqrt(1.0_dp - sps**2)
    end subroutine get_GSW

    pure subroutine Ring_Current(xsm, y, zr, dzsx, dzsy, sps, cps, a5, a19, a20, a21, bx, by, bz)
        implicit none
        real(dp), intent(in)  :: xsm, y               ! SM 坐标 (RE)
        real(dp), intent(in)  :: zr, dzsx, dzsy       ! 尾电流片形状及梯度（环电流借用）
        real(dp), intent(in)  :: sps, cps             ! sin(ψ), cos(ψ)，用于 SM↔GSM 转换
        real(dp), intent(in)  :: a5                   ! 环电流振幅 (nT·RE³ 量级)
        real(dp), intent(in)  :: a19                  ! 环电流特征半径 (RE)
        real(dp), intent(in)  :: a20                  ! 电流片基本半厚度 (RE)
        real(dp), intent(in)  :: a21                  ! 电流片日侧增厚量 (RE)
        real(dp), intent(out) :: bx, by, bz           ! 输出：GSM 坐标系下场 (nT)

        real(dp) :: xsm2          ! XSM 的平方，用于环电流半径计算
        real(dp) :: dsqt          ! √(XSM² + A02)，环电流开关函数的分母
        real(dp) :: fa0           ! 开关函数 [0,1]，控制电流片从夜侧(0)到日侧(1)的过渡
        real(dp) :: ddr           ! 局部电流片半厚度 = D0 + DD·FA0
        real(dp) :: dfa0          ! FA0 对 XSM 的导数，用于厚度梯度修正

        real(dp) :: tr            ! 到场点的距离：√(ZR² + DDR²)
        real(dp) :: rtr           ! 1/TR，距离的倒数
        real(dp) :: ro2           ! 在电流片平面内的径向距离平方：XSM² + Y²
        real(dp) :: adrt          ! ADR + TR，环电流中心到场点的等效距离
        real(dp) :: adrt2         ! ADRT 的平方

        real(dp) :: fk            ! 空间衰减核：1/(ADRT² + RO2)
        real(dp) :: dsfc          ! √(FK)，中间量
        real(dp) :: fc            ! FK²·√FK，总衰减权重
        real(dp) :: facxy         ! XY 平面场的公共前置因子：3·ADRT·FC/TR

        real(dp) :: xzr           ! XSM·ZR，径向-垂直耦合项
        real(dp) :: yzr           ! Y·ZR，方位角-垂直耦合项
        real(dp) :: xzyz          ! 电流片翘曲在水平面的梯度投影：XSM·DZSX + Y·DZSY
        real(dp) :: faq           ! Z 分量的几何修正项（含翘曲与厚度梯度）

        real(dp) :: dbx_sm        ! SM 坐标系中 BX（径向分量，未乘振幅）
        real(dp) :: dby_sm        ! SM 坐标系中 BY（方位角分量，未乘振幅）
        real(dp) :: dbz_sm        ! SM 坐标系中 BZ（垂直分量，未乘振幅）

        !-------------------------------------------------------------------
        ! 1. 环电流片厚度：夜侧薄 (≈D0)，日侧厚 (D0+DD)
        !    FA0 是一个从夜侧(≈0)到日侧(≈1)平滑过渡的开关函数
        !-------------------------------------------------------------------
        xsm2  = xsm**2
        dsqt  = sqrt(xsm2 + A02)                    ! √(XSM² + 25)
        fa0   = 0.5_dp * (1.0_dp + xsm / dsqt)      ! 开关函数，-∞→0, +∞→1
        ddr   = a20 + a21 * fa0                        ! 局部厚度
        dfa0  = HA02 / dsqt**3                       ! FA0 对 XSM 的导数

        !-------------------------------------------------------------------
        ! 2. 相对于电流片的位置
        !    ZR：垂直偏离电流片中心（ZS 是尾电流片翘曲面，环电流"借用"它）
        !    TR：到电流片轴线的距离
        !-------------------------------------------------------------------
        tr  = sqrt(zr**2 + ddr**2)
        rtr = 1.0_dp / tr
        ro2 = xsm2 + y**2

        !-------------------------------------------------------------------
        ! 3. 空间衰减函数 FK
        !    描述场强随距环电流中心距离增大而衰减
        !-------------------------------------------------------------------
        adrt  = a19 + tr
        adrt2 = adrt**2
        fk    = 1.0_dp / (adrt2 + ro2)
        dsfc  = sqrt(fk)
        fc    = fk**2 * dsfc                          ! 衰减权重

        !-------------------------------------------------------------------
        ! 4. SM 坐标系中的场分量
        !    注意：Y 轴在 SM 和 GSM 中相同（旋转轴），所以 BY 不需要转换
        !-------------------------------------------------------------------
        facxy = 3.0_dp * adrt * fc * rtr
        xzr   = xsm * zr
        yzr   = y * zr

        dbx_sm = facxy * xzr                           ! SM 中 X 分量（径向）
        dby_sm = facxy * yzr                           ! SM 中 Y 分量（方位角）

        ! Z 分量包含电流片翘曲的几何修正
        xzyz   = xsm * dzsx + y * dzsy
        faq    = zr * xzyz - ddr * a21 * dfa0 * xsm
        dbz_sm = fc * (2.0_dp * adrt2 - ro2) + facxy * faq

        !-------------------------------------------------------------------
        ! 5. 转回 GSM，并乘以振幅 A5
        !    SM→GSM 是绕 Y 轴旋转 ψ：X' = X·CPS + Z·SPS, Z' = Z·CPS - X·SPS
        !-------------------------------------------------------------------
        bx = a5 * (dbx_sm * cps + dbz_sm * sps)
        by = a5 * dby_sm
        bz = a5 * (dbz_sm * cps - dbx_sm * sps)
    end subroutine Ring_Current

    pure subroutine Tail_Current(xsm, y, zr, dzsx, dzsy, sps, cps, a1, a2, a16, a17, a20, a26, a24, a25, a27, a28, a29, bx, by, bz)
        implicit none
        real(dp), intent(in)  :: xsm, y               ! SM 坐标 (RE)
        real(dp), intent(in)  :: zr                   ! ZSM - ZS（已算好）
        real(dp), intent(in)  :: dzsx, dzsy           ! 尾电流片翘曲梯度
        real(dp), intent(in)  :: sps, cps             ! sin(ψ), cos(ψ)
        real(dp), intent(in)  :: a1, a2, a16, a17     ! 振幅（含倾角调制）
        real(dp), intent(in)  :: a20                  ! 电流片基础半厚度
        real(dp), intent(in)  :: a26                  ! Y 方向增厚系数
        real(dp), intent(in)  :: a24                  ! 尾电流特征半径
        real(dp), intent(in)  :: a25, a27             ! 空间约束参数
        real(dp), intent(in)  :: a28                  ! 尾电流 X 方向中心
        real(dp), intent(in)  :: a29                  ! 日侧增厚速率
        real(dp), intent(out) :: bx, by, bz           ! GSM 坐标系下场 (nT)


        ! 局部工作变量
        real(dp) :: y2           ! Y 的平方
        real(dp) :: xsm2         ! XSM 的平方
        real(dp) :: dely2        ! DEL·Y²，Y 方向电流片增厚项
        real(dp) :: d            ! 电流片总半厚度（含 Y 方向增厚和日侧增厚）
        real(dp) :: d2           ! D 的平方
        real(dp) :: t            ! 到场点的距离：√(ZR² + D²)
        
        real(dp) :: xsmx         ! XSM - SX，相对于尾电流 X 中心的偏移
        real(dp) :: rdsq2        ! 1/(XSMX² + XLW2)，X 方向约束函数的核
        real(dp) :: rdsq         ! √(RDSQ2)
        real(dp) :: v            ! X 方向空间约束：[0,1]，日侧→0，夜侧→1
        real(dp) :: dvx          ! V 对 XSM 的导数
        real(dp) :: xxd          ! XSM - XD，日侧增厚的参考偏移
        real(dp) :: rqd          ! 1/(XXD² + XLD2)，日侧增厚约束核
        real(dp) :: rqds         ! √(RQD)
        
        real(dp) :: om           ! OM 函数：√(√(XSM²+16) - XSM)，控制电流片 X 方向尺度
        real(dp) :: oms          ! OM 对 XSM 的导数
        real(dp) :: rdy          ! 1/(P + Q·OM)，Y 方向约束尺度
        real(dp) :: rdy2         ! RDY 的平方
        real(dp) :: omsv         ! OMS·V，OM 与 V 的耦合项
        real(dp) :: fy            ! Y 方向高斯约束：1/(1 + Y²·RDY²)
        real(dp) :: w             ! 总空间权重 W = V·FY，将电流限制在磁尾特定区域
        
        real(dp) :: yfy1         ! 2·FY·Y²·RDY²，FY 对 Y 的导数中间量
        real(dp) :: fypr         ! YFY1·RDY，FY 对 RDY 的导数
        real(dp) :: fydy         ! FYPR·FY，FY 对 Y 的等效导数
        real(dp) :: dwx          ! W 对 X 的等效梯度（含 V 和 FY 的贡献）
        real(dp) :: ydwy         ! W 对 Y 的等效梯度（负号，高斯衰减）
        real(dp) :: ddy          ! 电流片厚度对 Y 的导数：2·DEL·Y
        
        real(dp) :: att          ! AT + T，特征半径加到场距离
        real(dp) :: s1           ! √(ATT² + RO2)，到场点与特征点的综合距离
        real(dp) :: f5           ! 1/S1，一阶空间衰减核
        real(dp) :: f7           ! 1/(S1 + ATT)，辅助衰减函数
        real(dp) :: f1           ! F5·F7，模式 1 的衰减权重
        real(dp) :: f3           ! F5³，模式 2 的衰减权重
        real(dp) :: f9           ! ATT·F3，模式 2 的辅助项
        
        real(dp) :: fs           ! 几何修正项：ZR·XZYZ - D·Y·DDY + ADSL（含翘曲与厚度梯度）
        real(dp) :: xdwx         ! XSM·DWX + YDWY，W 梯度在径向的投影
        real(dp) :: rtt          ! 1/T
        real(dp) :: wt           ! W·RTT，权重除以距离
        real(dp) :: brrz1       ! WT·F1，模式 1 的径向-垂直耦合系数
        real(dp) :: brrz2       ! WT·F3，模式 2 的径向-垂直耦合系数
        
        real(dp) :: dbxc1        ! 模式 1 的 SM 径向分量：BRRZ1·XZR
        real(dp) :: dbxc2        ! 模式 2 的 SM 径向分量：BRRZ2·XZR
        real(dp) :: dbzc1        ! 模式 1 的 SM 垂直分量：W·F5 + XDWX·F7 + WTFS·F1
        real(dp) :: dbzc2        ! 模式 2 的 SM 垂直分量：W·F9 + XDWX·F1 + WTFS·F3
        
        real(dp) :: xzr          ! XSM·ZR，径向-垂直耦合项
        real(dp) :: yzr          ! Y·ZR，方位角-垂直耦合项
        real(dp) :: xzyz         ! XSM·DZSX + Y·DZSY，电流片翘曲在水平面的梯度投影
        
        real(dp) :: gamh         ! GAM·H，日侧增厚量
        real(dp) :: h            ! 日侧增厚开关函数：0.5·(1 + XXD·RQDS)
        real(dp) :: hs           ! H 对 XSM 的导数
        real(dp) :: xghs         ! XSM·GAM·HS，日侧增厚的 X 方向修正
        real(dp) :: adsl         ! -D·XGHS，日侧增厚对几何修正的贡献
        
        real(dp) :: dbldel       ! 2·DEL，Y 方向厚度梯度系数
        real(dp) :: hxld2m       ! -0.5·XLD2，日侧增厚尺度相关的常数
        real(dp) :: hxlw2m       ! -0.5·XLW2，X 方向约束尺度相关的常数
        
        real(dp) :: tlt2         ! TILT²，倾角调制项
        
        real(dp) :: der1_1       ! 模式 1 转 GSM 后的 BX 分量
        real(dp) :: der2_1       ! 模式 1 转 GSM 后的 BY 分量（Y 轴不变）
        real(dp) :: der3_1       ! 模式 1 转 GSM 后的 BZ 分量
        real(dp) :: der1_2       ! 模式 2 转 GSM 后的 BX 分量
        real(dp) :: der2_2       ! 模式 2 转 GSM 后的 BY 分量
        real(dp) :: der3_2       ! 模式 2 转 GSM 后的 BZ 分量


        !-------------------------------------------------------------------
        ! 1. 电流片厚度 D
        !    基础厚度 D0 + Y 方向增厚 DEL·Y² + 日侧增厚 GAM·H
        !-------------------------------------------------------------------
        y2    = y**2
        xsm2  = xsm**2
        dely2 = a26 * y2
        d     = a20 + dely2

        ! 日侧增厚项（GAM 非零时激活）
        adsl = 0.0_dp;  xghs = 0.0_dp;  h = 0.0_dp
        hs   = 0.0_dp;  gamh = 0.0_dp

        if (abs(a29) >= 1.0e-6_dp) then
            hxld2m = -0.5_dp * XLD2
            xxd    = xsm - XD
            rqd    = 1.0_dp / (xxd**2 + XLD2)
            rqds   = sqrt(rqd)
            h      = 0.5_dp * (1.0_dp + xxd * rqds)
            hs     = hxld2m * rqd * rqds
            gamh   = a29 * h
            d      = d + gamh
            xghs   = xsm * a29 * hs
            adsl   = -d * xghs
        end if

        d2 = d**2

        !-------------------------------------------------------------------
        ! 2. 到场点的距离 T = √(ZR² + D²)
        !    ZR 是相对于电流片中心的垂直偏离
        !-------------------------------------------------------------------
        t = sqrt(zr**2 + d2)

        !-------------------------------------------------------------------
        ! 3. 空间权重函数 W = V·FY
        !    将尾电流限制在磁尾特定区域
        !-------------------------------------------------------------------
        xsmx  = xsm - a28
        hxlw2m = -0.5_dp * XLW2
        rdsq2 = 1.0_dp / (xsmx**2 + XLW2)
        rdsq  = sqrt(rdsq2)
        v     = 0.5_dp * (1.0_dp - xsmx * rdsq)       ! X 方向衰减：日侧→0，夜侧→1
        dvx   = hxlw2m * rdsq * rdsq2                  ! V 对 XSM 的导数

        ! OM 函数：描述电流片在 X 方向的空间尺度
        om    = sqrt(sqrt(xsm2 + 16.0_dp) - xsm)
        oms   = -om / (om**2 + xsm) * 0.5_dp

        ! Y 方向约束
        rdy   = 1.0_dp / (a25 + a27 * om)
        omsv  = oms * v
        rdy2  = rdy**2
        fy    = 1.0_dp / (1.0_dp + y2 * rdy2)         ! Y 方向高斯型约束
        w     = v * fy                                  ! 总空间权重 [0,1]

        ! 权重函数的梯度（用于场分量计算）
        yfy1  = 2.0_dp * fy * y2 * rdy2
        fypr  = yfy1 * rdy
        fydy  = fypr * fy
        dwx   = dvx * fy + fydy * a27 * omsv             ! W 对 X 的等效梯度
        ydwy  = -v * yfy1 * fy                          ! W 对 Y 的等效梯度

        !-------------------------------------------------------------------
        ! 4. 电流片厚度梯度（Y 方向）
        !-------------------------------------------------------------------
        dbldel = 2.0_dp * a26
        ddy    = dbldel * y

        !-------------------------------------------------------------------
        ! 5. 空间衰减函数 F1, F3, F5, F7, F9
        !    描述场强随距电流系统中心距离增大而衰减
        !-------------------------------------------------------------------
        att = a24 + t
        s1  = sqrt(att**2 + xsm2 + y2)
        f5  = 1.0_dp / s1
        f7  = 1.0_dp / (s1 + att)
        f1  = f5 * f7
        f3  = f5**3
        f9  = att * f3

        ! 几何修正项：电流片翘曲与厚度变化的综合影响
        xzyz = xsm * dzsx + y * dzsy
        fs   = zr * xzyz - d * y * ddy + adsl

        !-------------------------------------------------------------------
        ! 6. 基础模式 1 和 2 的场分量（在 SM 中计算，再转 GSM）
        !-------------------------------------------------------------------
        xzr   = xsm * zr
        yzr   = y * zr
        xdwx  = xsm * dwx + ydwy
        rtt   = 1.0_dp / t
        wt    = w * rtt

        ! 模式 1（F1 衰减）
        brrz1 = wt * f1
        dbxc1 = brrz1 * xzr          ! SM 中径向分量
        dbzc1 = w * f5 + xdwx * f7 + wt * fs * f1   ! SM 中垂直分量

        ! 模式 2（F3 衰减）
        brrz2 = wt * f3
        dbxc2 = brrz2 * xzr
        dbzc2 = w * f9 + xdwx * f1 + wt * fs * f3

        ! SM → GSM 转换（绕 Y 轴旋转 ψ）
        der1_1 = dbxc1 * cps + dbzc1 * sps
        der2_1 = brrz1 * yzr          ! Y 分量在 SM/GSM 中相同
        der3_1 = dbzc1 * cps - dbxc1 * sps

        der1_2 = dbxc2 * cps + dbzc2 * sps
        der2_2 = brrz2 * yzr
        der3_2 = dbzc2 * cps - dbxc2 * sps

        !-------------------------------------------------------------------
        ! 7. 叠加振幅与倾角调制（T89c 改进）
        !    总振幅 = A_base + A_tilt · TILT²
        !-------------------------------------------------------------------
        tlt2 = atan2(sps, cps)**2

        bx = (a1 + a16 * tlt2) * der1_1 + (a2 + a17 * tlt2) * der1_2
        by = (a1 + a16 * tlt2) * der2_1 + (a2 + a17 * tlt2) * der2_2
        bz = (a1 + a16 * tlt2) * der3_1 + (a2 + a17 * tlt2) * der3_2
    end subroutine Tail_Current

    pure subroutine Closure_Currents(x, y, z, sps, a3, a4, a30, bx, by, bz)
        implicit none
        real(dp), intent(in)  :: x, y, z        ! GSM 坐标 (RE)
        real(dp), intent(in)  :: sps            ! sin(ψ)，倾角正弦（反对称项需要）
        real(dp), intent(in)  :: a3             ! 对称项振幅 A(3)
        real(dp), intent(in)  :: a4             ! 反对称项振幅 A(4)
        real(dp), intent(in)  :: a30            ! 闭合电流 Y 约束尺度 A(30) = DYC
        real(dp), intent(out) :: bx, by, bz    ! GSM 坐标系下场 (nT)

        ! 局部工作变量
        real(dp) :: zpl, zmn       ! Z ± RT，南北两个等效电流层位置
        real(dp) :: rogsm2         ! X² + Y²，GSM 赤道面径向距离平方
        real(dp) :: spl, smn       ! √(ZPL² + ROGSM2)，到场点的距离（北、南）
        real(dp) :: xsxc           ! X - SXC，相对于 X 中心的偏移
        real(dp) :: rqc2, rqc      ! 1/(XSXC² + XLWC2) 及其平方根
        real(dp) :: dyc2           ! DYC²
        real(dp) :: rdyc2          ! 1/DYC²
        real(dp) :: drdyc2         ! -2/DYC²
        real(dp) :: fyc            ! Y 方向高斯约束：1/(1 + Y²/DYC²)
        real(dp) :: wc             ! X-Y 空间约束：0.5*(1 - XSXC*RQC)*FYC
        real(dp) :: dwcx           ! WC 对 X 的导数
        real(dp) :: dwcy           ! WC 对 Y 的导数
        real(dp) :: szrp, szrm     ! 1/(SPL + ZPL), 1/(SMN - ZMN)，电流层权重
        real(dp) :: xywc           ! X*DWCX + Y*DWCY，WC 梯度在径向投影
        real(dp) :: wcsp, wcsm     ! WC/SPL, WC/SMN，归一化空间约束
        real(dp) :: fxyp, fxym     ! 等效电流层 X 方向耦合（北、南）
        real(dp) :: fxpl, fxmn     ! X*FXYP, -X*FXYM，X 分量（对称/反对称）
        real(dp) :: fypl, fymn     ! Y*FXYP, -Y*FXYM，Y 分量（对称/反对称）
        real(dp) :: fzpl, fzmn     ! 等效电流层 Z 分量（北、南）
        real(dp) :: bx_sym, bx_asym
        real(dp) :: by_sym, by_asym
        real(dp) :: bz_sym, bz_asym

        ! 南北等效电流层位置
        zpl = z + RT
        zmn = z - RT
        rogsm2 = x**2 + y**2

        ! 到场点的距离
        spl = sqrt(zpl**2 + rogsm2)
        smn = sqrt(zmn**2 + rogsm2)

        ! X-Y 方向空间约束
        xsxc = x - SXC
        rqc2 = 1.0_dp / (xsxc**2 + XLWC2)
        rqc  = sqrt(rqc2)

        dyc2 = a30**2
        rdyc2 = 1.0_dp / dyc2
        drdyc2 = -2.0_dp * rdyc2

        fyc = 1.0_dp / (1.0_dp + y**2 * rdyc2)
        wc  = 0.5_dp * (1.0_dp - xsxc * rqc) * fyc

        dwcx = (-0.5_dp * XLWC2) * rqc2 * rqc * fyc
        dwcy = drdyc2 * wc * fyc * y

        ! 等效电流层权重
        szrp = 1.0_dp / (spl + zpl)
        szrm = 1.0_dp / (smn - zmn)
        xywc = x * dwcx + y * dwcy

        wcsp = wc / spl
        wcsm = wc / smn

        fxyp = wcsp * szrp
        fxym = wcsm * szrm

        ! 各分量
        fxpl = x * fxyp
        fxmn = -x * fxym
        fypl = y * fxyp
        fymn = -y * fxym
        fzpl = wcsp + xywc * szrp
        fzmn = wcsm + xywc * szrm

        ! 对称项 (A3) 和反对称项 (A4，含倾角)
        bx_sym = fxpl + fxmn
        bx_asym = (fxpl - fxmn) * sps
        by_sym = fypl + fymn
        by_asym = (fypl - fymn) * sps
        bz_sym = fzpl + fzmn
        bz_asym = (fzpl - fzmn) * sps

        ! 总场
        bx = a3 * bx_sym + a4 * bx_asym
        by = a3 * by_sym + a4 * by_asym
        bz = a3 * bz_sym + a4 * bz_asym

    end subroutine Closure_Currents

    pure subroutine Chapman_Ferraro(x, y, z, sps, cps, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a18, bx, by, bz)
        implicit none
        real(dp), intent(in)  :: x, y, z        ! GSM 坐标 (RE)
        real(dp), intent(in)  :: sps, cps       ! sin(ψ), cos(ψ)
        real(dp), intent(in)  :: a6, a7, a8, a9 ! BX 方向振幅
        real(dp), intent(in)  :: a10, a11, a12, a13 ! BY 方向振幅
        real(dp), intent(in)  :: a14, a15       ! BZ 方向振幅
        real(dp), intent(in)  :: a18            ! DX，X 方向指数衰减尺度
        real(dp), intent(out) :: bx, by, bz    ! GSM 坐标系下场 (nT)

        ! 局部工作变量
        real(dp) :: dx            ! 局部拷贝 DX
        real(dp) :: w1            ! -0.5/DX，ECZ2 项系数
        real(dp) :: w2            ! -1.0/DX，ESZ 项系数
        real(dp) :: w3            ! -1.0/(3*DX)，ESZZ2 项系数
        real(dp) :: w4            ! -1.0/3，ESZZ2 辅助系数
        real(dp) :: w5            ! -0.5，ECZ2 辅助系数
        real(dp) :: w6            ! -3.0，ESZY2 项系数
        real(dp) :: a610          ! A6*W1 + A10*W5，预组合系数
        real(dp) :: a711          ! A7*W2 - A11，预组合系数
        real(dp) :: a812          ! A8*W2 + A12*W6，预组合系数
        real(dp) :: a913          ! A9*W3 + A13*W4，预组合系数
        real(dp) :: ex            ! exp(X/DX)，X 方向指数衰减核
        real(dp) :: ec            ! EX*CPS，倾角余弦投影
        real(dp) :: es            ! EX*SPS，倾角正弦投影
        real(dp) :: ecz           ! EC*Z，Z 方向耦合（BX 源）
        real(dp) :: esz           ! ES*Z，Z 方向耦合（BZ 源）
        real(dp) :: esy           ! ES*Y，Y 方向耦合（BY 源）
        real(dp) :: eszy2         ! ESZ*Y²，Y²Z 高阶耦合（BZ 源）
        real(dp) :: eszz2         ! ESZ*Z²，Z³ 高阶耦合（BZ 源）
        real(dp) :: ecz2          ! ECZ*Z，Z² 耦合（BZ 源）

        ! 组合系数（由 DX 决定）
        dx = a18
        w1 = -0.5_dp / dx
        w2 = -1.0_dp / dx
        w3 = -1.0_dp / (3.0_dp * dx)
        w4 = -1.0_dp / 3.0_dp
        w5 = -0.5_dp
        w6 = -3.0_dp

        ! 预组合振幅（减少乘法次数）
        a610 = a6 * w1 + a10 * w5
        a711 = a7 * w2 - a11
        a812 = a8 * w2 + a12 * w6
        a913 = a9 * w3 + a13 * w4

        ! 指数衰减及倾角投影
        ex = exp(x / dx)
        ec = ex * cps
        es = ex * sps

        ecz  = ec * z
        esz  = es * z
        esy  = es * y
        eszy2 = esz * y**2
        eszz2 = esz * z**2
        ecz2  = ecz * z

        ! BX 分量
        bx = a6 * ecz + a7 * es + a8 * esy * y + a9 * esz * z

        ! BY 分量
        by = a10 * ecz * y + a11 * esy + a12 * esy * y**2 + a13 * esy * z**2

        ! BZ 分量（含 DivB=0 约束的组合项）
        bz = a14 * ec + a15 * ec * y**2 + a610 * ecz2 + a711 * esz + a812 * eszy2 + a913 * eszz2

    end subroutine Chapman_Ferraro

    pure subroutine before_caculate(x, y, z, sps, cps, a22, a23, xsm, zsm, zs, dzsx, dzsy, zr)
        implicit none
        real(dp), intent(in)  :: x, y, z      ! GSM 坐标 (RE)
        real(dp), intent(in)  :: sps, cps     ! sin(ψ), cos(ψ)
        real(dp), intent(in)  :: a22          ! 铰链距离 A(22)
        real(dp), intent(in)  :: a23          ! Y 方向翘曲振幅 A(23)
        real(dp), intent(out) :: xsm, zsm     ! SM 坐标
        real(dp), intent(out) :: zs           ! 尾电流片高度（SM 坐标系中）
        real(dp), intent(out) :: dzsx         ! ZS 对 XSM 的偏导数
        real(dp), intent(out) :: dzsy         ! ZS 对 Y 的偏导数
        real(dp), intent(out) :: zr           ! ZSM - ZS，相对于电流片的垂直偏移


        ! 局部变量
        real(dp) :: htp          ! 0.5 * tan(ψ)，翘曲幅度的一半
        real(dp) :: xrc          ! XSM + RC，铰链点偏移后的坐标
        real(dp) :: xrc16        ! XRC² + 16
        real(dp) :: sxrc         ! √(XRC² + 16)
        real(dp) :: zs1          ! 无 Y 翘曲时的基础尾电流片高度
        real(dp) :: y2, y4, y410 ! Y 的幂次及辅助量
        real(dp) :: sy4, gsy4    ! SPS/Y410, G*SY4
        real(dp) :: d2zsgy       ! ZS 对 Y 的二阶导数中间量

        ! 1. 倾角三角函数
        htp = 0.5_dp * (sps / cps)   ! = 0.5 * tan(ψ)

        ! 2. GSM → SM 坐标转换（绕 Y 轴旋转 ψ）
        xsm = x * cps - z * sps
        zsm = x * sps + z * cps

        ! 3. 尾电流片形状 ZS(XSM, Y)
        !    基础项：随 XSM 向夜侧弯曲（铰链效应）
        !    Y 翘曲项：随 Y 增大而下垂（喇叭口效应）
        xrc   = xsm + a22
        xrc16 = xrc**2 + 16.0_dp
        sxrc  = sqrt(xrc16)

        ! 基础翘曲（仅与 XSM 有关）
        zs1   = htp * (xrc - sxrc)

        ! Y 方向翘曲（与 Y⁴ 成正比，G 控制幅度）
        y2    = y**2
        y4    = y2**2
        y410  = y4 + 1.0e4_dp
        sy4   = sps / y410
        gsy4  = a23 * sy4
        zs    = zs1 - gsy4 * y4

        ! 4. ZS 的梯度（用于场分量计算）
        !    DZSX：电流片在 X 方向的倾斜（影响 BX, BZ 耦合）
        !    DZSY：电流片在 Y 方向的倾斜（影响 BY, BZ 耦合）
        dzsx  = -zs1 / sxrc           ! ZS1 对 XSM 的导数

        d2zsgy = -sy4 / y410 * 4.0e4_dp * y2 * y
        dzsy   = a23 * d2zsgy           ! ZS 对 Y 的导数

        ! 5. 相对于电流片的垂直偏移（环电流和尾电流共享）
        zr = zsm - zs
    end subroutine before_caculate

    pure subroutine get_T89c_magnetic(iopt, nowtime, solar_wind, R_ecef, B_ecef)
        implicit none
        integer, intent(in) :: iopt
        real(dp), intent(in) :: R_ecef(3)
        real(dp), intent(in) :: solar_wind(3)
        type(datetime), intent(in) :: nowtime
        real(dp), intent(out) :: B_ecef(3)

        real(dp) :: param_a(30)
        real(dp) :: R_gsw(3)                ! GSM 坐标 (RE)
        real(dp) :: B_gsw(3)                ! GSM 坐标系T89磁场 (nT)
        real(dp) :: B_igrf(3)               ! IGRF 磁场 (nT)

        real(dp) :: xsm, zsm                ! SM 坐标 (RE)
        real(dp) :: zs                      ! 尾电流片高度（SM 坐标系中）
        real(dp) :: zr, dzsx, dzsy          ! 尾电流片形状及梯度（环电流借用）
        real(dp) :: sps, cps                ! sin(ψ), cos(ψ)，用于 SM↔GSM 转换
        real(dp) :: trun_matrix(3,3)        ! GSW坐标转移矩阵

        real(dp) :: RC_bx, RC_by, RC_bz     ! 环电流磁场分量
        real(dp) :: TC_bx, TC_by, TC_bz     ! 尾电流磁场分量
        real(dp) :: CC_bx, CC_by, CC_bz     ! 闭合电流磁场分量
        real(dp) :: CF_bx, CF_by, CF_bz     ! 磁层顶感应电流磁场分量
        integer :: i

        call get_igrf(R_ecef, 13, B_igrf)

        do i = 1, 30
        param_a(i)=PARAM(i, iopt)
        end do

        call get_GSW(nowtime, solar_wind, trun_matrix, sps, cps)
        R_gsw = matmul(trun_matrix,R_ecef)/RE

        call before_caculate(R_gsw(1), R_gsw(2), R_gsw(3), sps, cps, param_a(22), param_a(23), xsm, zsm, zs, dzsx, dzsy, zr)
        call Ring_Current(xsm, R_gsw(2), zr, dzsx, dzsy, sps, cps, param_a(5), param_a(19), param_a(20), param_a(21), RC_bx, RC_by, RC_bz)
        call Tail_Current(xsm, R_gsw(2), zr, dzsx, dzsy, sps, cps, param_a(1), param_a(2), param_a(16), param_a(17), param_a(20), param_a(26), param_a(24), param_a(25), param_a(27), param_a(28), param_a(29), TC_bx, TC_by, TC_bz)
        call Closure_Currents(R_gsw(1), R_gsw(2), R_gsw(3), sps, param_a(3), param_a(4), param_a(30), CC_bx, CC_by, CC_bz)
        call Chapman_Ferraro(R_gsw(1), R_gsw(2), R_gsw(3), sps, cps, param_a(6), param_a(7), param_a(8), param_a(9), param_a(10), param_a(11), param_a(12), param_a(13), param_a(14), param_a(15), param_a(18), CF_bx, CF_by, CF_bz)

        B_gsw(1) = RC_bx + TC_bx + CC_bx + CF_bx
        B_gsw(2) = RC_by + TC_by + CC_by + CF_by
        B_gsw(3) = RC_bz + TC_bz + CC_bz + CF_bz

        B_ecef = matmul(transpose(trun_matrix), B_gsw) * 1d-9
        B_ecef = B_ecef + B_igrf

    end subroutine get_T89c_magnetic   

end module t89c