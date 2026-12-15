#include <cmath>
#include <array>
#include <stdexcept>
#include <algorithm>
#include <cassert>
#include <limits>
#include <print>
#include <fstream>
#include <iomanip>
#include <random>
#include <string>

constexpr int MAX_ITER = 1000;
constexpr double EPS = std::numeric_limits<double>::epsilon() * 100.0;
constexpr double FPMIN = std::numeric_limits<double>::min();

constexpr double STIRLING_THRESHOLD = 10.0;

// https://en.wikipedia.org/wiki/Lanczos_approximation
// https://en.wikipedia.org/wiki/Stirling%27s_approximation#Stirling's_formula_for_the_gamma_function
double log_gamma(double z)
{
    // Выбирается на основе Re(z+g+0.5) > 0
    static constexpr double G = 7.0;

    // Re(z+7.5) > 0 <-> Re(z) > -7.5, (z действительное > 0 -> Re(z) > 0)

    // Коэффициенты для g=7, n=9
    // 9 штук будет достаточно для double
    static constexpr std::array<double, 9> P =
    {
        0.99999999999980993,
        676.5203681218851,
        -1259.1392167224028,
        771.32342877765313,
        -176.61502916214059,
        12.507343278686905,
        -0.13857109526572012,
        9.9843695780195716e-6,
        1.5056327351493116e-7
    };

    if (!std::isfinite(z) || z <= 0.0)
        throw std::invalid_argument("Invalid gamma argument");

    // Формула отражения: Г(z) * Г(1 - z) = pi / sin(pi * z)
    if (z < 0.5)
        return std::log(M_PI) - std::log(std::sin(M_PI * z)) - log_gamma(1.0 - z);

    // ln(Γ(z)) = (z - 0.5) * ln(z) - z + 0.5 * ln(2 * pi) + 1/(12z) - 1/(360z^3) + 1/(1260z^5) - 1/(1680z^7)
    if (z >= STIRLING_THRESHOLD)
    {
        double inv_z = 1.0 / z;
        double inv_z2 = inv_z * inv_z; // 1/z^2

        double series = 1.0 / 12.0 * inv_z;
        series -= 1.0 / 360.0 * inv_z * inv_z2; // 1/z^3
        series += 1.0 / 1260.0 * inv_z * inv_z2 * inv_z2; // 1/z^5
        series -= 1.0 / 1680.0 * inv_z * inv_z2 * inv_z2 * inv_z2; // 1/z^7

        return (z - 0.5) * std::log(z) - z + 0.5 * std::log(2.0 * M_PI) + series;
    }

    z -= 1.0;

    double x = P[0];

    for (int i = 1; i < P.size(); ++i)
        x += P[i] / (z + i);

    double t = z + G + 0.5;

    return 0.5 * std::log(2.0 * M_PI) + (z + 0.5) * std::log(t) - t + std::log(x);
}

#define BOUND_IF_LOW(v) do { if (std::abs(v) < FPMIN) v = FPMIN; } while(0)

// https://en.wikipedia.org/wiki/Gauss%27s_continued_fraction#The_series_2F1
// https://en.wikipedia.org/wiki/Lentz's_algorithm
static double beta_frac(double a, double b, double x)
{
    // Идея в том, что этот алгоритм вычисляет дробь сверху вниз,
    // а не снизу вверх, как в обычной рекуррентной формуле,
    // что позволяет достичь желаемой точности, так как
    // не надо заранее задавать, сколько членов нужно вычислить

    // q_{ab}, q_{ap}, q_{am}
    double qab = a + b;
    double qap = a + 1.0;
    double qam = a - 1.0;

    // C_0
    double c = 1.0;

    // D_0
    double d = 1.0 - qab * x / qap;
    BOUND_IF_LOW(d);

    d = 1.0 / d;

    // h_0 - начальное приближение
    double h = d;

    for (int m = 1; m <= MAX_ITER; ++m)
    {
        int m2 = 2 * m;

        // d_m, m=2n-1
        double aa = m * (b - m) * x / ((qam + m2) * (a + m2));

        // D_m
        d = 1.0 + aa * d;
        BOUND_IF_LOW(d);

        // C_m
        c = 1.0 + aa / c;
        BOUND_IF_LOW(c);

        d = 1.0 / d;
        h *= d * c;

        // d_m, m=2n
        aa = -(a + m) * (qab + m) * x / ((a + m2) * (qap + m2));

        d = 1.0 + aa * d;
        BOUND_IF_LOW(d);
        
        // C_m
        c = 1.0 + aa / c;
        BOUND_IF_LOW(c);

        d = 1.0 / d;
        double delta = d * c;

        // h_m
        h *= delta;

        // Сходится, когда отношение двух соседних приближений должно быть близко к 1
        if (std::abs(delta - 1.0) < EPS)
            return h;
    }

    throw std::runtime_error("Beta fraction did not converge");
}

#undef BOUND_IF_LOW

static double regularized_beta(double x, double a, double b)
{
    if (x <= 0.0) return 0.0;
    if (x >= 1.0) return 1.0;

    double log_bt = log_gamma(a + b) - log_gamma(a) - log_gamma(b) + a * std::log(x) + b * std::log1p(-x);
    double bt = std::exp(log_bt);

    double result;

    // используем симметрию I_{x}(a, b) = 1 - I_{1-x}(b, a)
    // для численной устойчивости, например,
    // если I_{x}(a, b) близко к 1, то метод Ленца может сходиться очень медленно,
    // а если взять I_{1-x}(b, a), то результат будет близок к 0, и метод Ленца будет сходиться быстрее
    if (x < (a + 1.0) / (a + b + 2.0))
        result = bt * beta_frac(a, b, x) / a;
    else
        result = 1.0 - bt * beta_frac(b, a, 1.0 - x) / b;

    return std::clamp(result, 0.0, 1.0);
}

class BetaDistribution
{
private:
    double m_Alpha;
    double m_Beta;

public:
    BetaDistribution(double alpha, double beta) : m_Alpha(alpha), m_Beta(beta)
    {
        if (alpha <= 0.0 || beta <= 0.0 || !std::isfinite(alpha) || !std::isfinite(beta))
            throw std::invalid_argument("Alpha and beta must be positive");
    }

    double cdf(double x) const
    {
        if (std::isnan(x))
            throw std::invalid_argument("Invalid x");

        return regularized_beta(x, m_Alpha, m_Beta);
    }

    double quantile(double p) const
    {
        if (std::isnan(p) || p < 0.0 || p > 1.0)
            throw std::invalid_argument("Probability must be in [0, 1]");

        if (p == 0.0) return 0.0;
        if (p == 1.0) return 1.0;

        // метод бисекции для B_{alpha, beta}(x_p) = p
        double left = 0.0;
        double right = 1.0;

        for (int i = 0; i < MAX_ITER; ++i)
        {
            double mid = (left + right) / 2.0;
            double value = cdf(mid);

            if (value < p)
                left = mid;
            else
                right = mid;

            if (right - left < EPS)
                break;
        }

        return (left + right) / 2.0;
    }
};

void save_cdf(const BetaDistribution& dist, const std::string& path, int points = 1001)
{
    std::ofstream out(path);
    if (!out)
        throw std::runtime_error("Cannot open file: " + path);

    out << std::setprecision(17);
    out << "x,cdf\n";

    for (int i = 0; i < points; ++i)
    {
        double x = static_cast<double>(i) / (points - 1);
        out << x << ',' << dist.cdf(x) << '\n';
    }
}

// Проверка на равномерное распределение: Uniform(0, 1) = Beta(1, 1)
void test_uniform()
{
    // CDF(x) = x
    BetaDistribution dist(1.0, 1.0);

    assert(std::abs(dist.cdf(0.25) - 0.25) < EPS);
    assert(std::abs(dist.cdf(0.5) - 0.5) < EPS);
    assert(std::abs(dist.cdf(0.75) - 0.75) < EPS);

    assert(std::abs(dist.quantile(0.25) - 0.25) < EPS);
    assert(std::abs(dist.quantile(0.5) - 0.5) < EPS);
    assert(std::abs(dist.quantile(0.75) - 0.75) < EPS);
}

void test_beta22()
{
    BetaDistribution dist(2.0, 2.0);

    auto expected = [](double x)
    {
        return 3.0 * x * x - 2.0 * x * x * x;
    };

    for (double x : { 0.1, 0.2, 0.5, 0.8 })
        assert(std::abs(dist.cdf(x) - expected(x)) < EPS);

    assert(std::abs(dist.quantile(0.5) - expected(0.5)) < EPS);
}

void test_beta25()
{
    BetaDistribution dist(2.0, 5.0);

    auto expected = [](double x)
    {
        return 1.0 - std::pow(1.0 - x, 5) * (1.0 + 5.0 * x);
    };

    for (double x : { 0.1, 0.2, 0.5, 0.8 })
        assert(std::abs(dist.cdf(x) - expected(x)) < EPS);
}

void test_boundaries()
{
    BetaDistribution dist(2.0, 5.0);

    assert(dist.cdf(-1.0) == 0.0);
    assert(dist.cdf(0.0) == 0.0);
    assert(dist.cdf(1.0) == 1.0);
    assert(dist.cdf(2.0) == 1.0);

    assert(dist.quantile(0.0) == 0.0);
    assert(dist.quantile(1.0) == 1.0);
}

void test_symmetry()
{
    BetaDistribution first(2.0, 5.0);
    BetaDistribution second(5.0, 2.0);

    for (double x : { 0.1, 0.2, 0.4, 0.5, 0.8, 0.9 })
    {
        double lhs = first.cdf(x);
        double rhs = 1.0 - second.cdf(1.0 - x);

        assert(std::abs(lhs - rhs) < EPS);
    }
}

void test_quantile_consistency()
{
    BetaDistribution dist(2.0, 5.0);

    for (double p : { 0.01, 0.1, 0.25, 0.5, 0.75, 0.9, 0.99 })
    {
        double x = dist.quantile(p);
        assert(std::abs(dist.cdf(x) - p) < EPS);
    }
}

void test_stirling_continuity()
{
    const double z_lo = STIRLING_THRESHOLD - 1e-6;
    const double z_hi = STIRLING_THRESHOLD + 1e-6;

    double l_lo = log_gamma(z_lo);
    double l_hi = log_gamma(z_hi);

    assert(std::abs(l_hi - l_lo) < 1e-5);
}

int main()
{
    test_uniform();
    test_beta22();
    test_beta25();
    test_boundaries();
    test_symmetry();
    test_quantile_consistency();
    test_stirling_continuity();

    std::println("All tests passed!");

    BetaDistribution dist(0.2, 0.5);
    //BetaDistribution dist(2000, 5000);
    save_cdf(dist, "cdf.csv");
    std::println("Saved cdf.csv");

    return 0;
}