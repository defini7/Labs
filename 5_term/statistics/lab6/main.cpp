#include <cmath>
#include <array>
#include <stdexcept>
#include <algorithm>
#include <cassert>
#include <limits>
#include <print>

constexpr int MAX_ITER = 67;
constexpr double EPS = std::numeric_limits<double>::epsilon() * 10.0;
constexpr double FPMIN = std::numeric_limits<double>::min();

// https://en.wikipedia.org/wiki/Lanczos_approximation
static double LogGamma(double z)
{
    // выбирается на основе Re(z+g+0.5) > 0
    static constexpr double G = 7.0;

    // Re(z+7.5) > 0 <-> Re(z) > -7.5, (z действительное > 0 -> Re(z) > 0)

    // коэффициенты для g=7, n=9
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

    // Формула отражения: Г(z)Г(1-z) = pi / sin(pi*z)
    if (z < 0.5)
        return std::log(M_PI) - std::log(std::sin(M_PI * z)) - LogGamma(1.0 - z);

    z -= 1.0;

    double x = P[0];

    for (int i = 1; i < P.size(); ++i)
        x += P[i] / (z + i);

    double t = z + G + 0.5;

    return 0.5 * std::log(2.0 * M_PI) + (z + 0.5) * std::log(t) - t + std::log(x);
}

#define BOUND_IF_LOW(v) do { if (std::abs(v) < FPMIN) v = FPMIN; } while(0)

class BetaDistribution
{
private:
    double m_Alpha;
    double m_Beta;

    // https://en.wikipedia.org/wiki/Continued_fraction
    // https://en.wikipedia.org/wiki/Lentz's_algorithm
    static double BetaFraction(double a, double b, double x)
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

            // проверяем сходимость
            if (std::abs(delta - 1.0) < EPS)
                return h;
        }

        throw std::runtime_error("Beta fraction did not converge");
    }

    static double RegularizedBeta(double x, double a, double b)
    {
        if (x <= 0.0)
            return 0.0;

        if (x >= 1.0)
            return 1.0;

        double logBT = LogGamma(a + b) - LogGamma(a) - LogGamma(b) + a * std::log(x) + b * std::log1p(-x);
        double bt = std::exp(logBT);

        double result;

        // используем симметрию I_{x}(a, b) = 1 - I_{1-x}(b, a)
        if (x < (a + 1.0) / (a + b + 2.0))
            result = bt * BetaFraction(a, b, x) / a;
        else
            result = 1.0 - bt * BetaFraction(b, a, 1.0 - x) / b;

        return std::clamp(result, 0.0, 1.0);
    }

public:
    BetaDistribution(double alpha, double beta) : m_Alpha(alpha), m_Beta(beta)
    {
        if (alpha <= 0.0 || beta <= 0.0 || !std::isfinite(alpha) || !std::isfinite(beta))
            throw std::invalid_argument("Alpha and beta must be positive");
    }

    double CDF(double x) const
    {
        if (std::isnan(x))
            throw std::invalid_argument("Invalid x");

        return RegularizedBeta(x, m_Alpha, m_Beta);
    }

    double Quantile(double p) const
    {
        if (std::isnan(p) || p < 0.0 || p > 1.0)
            throw std::invalid_argument("Probability must be in [0, 1]");

        if (p == 0.0)
            return 0.0;

        if (p == 1.0)
            return 1.0;

        // метод бисекции для B_{alpha, beta}(x_p) = p
        double left = 0.0;
        double right = 1.0;

        for (int i = 0; i < MAX_ITER; ++i)
        {
            double mid = (left + right) / 2.0;
            double value = CDF(mid);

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

// Проверка на равномерное распределение: Uniform(0, 1) = Beta(1, 1)
void TestUniform()
{
    // CDF(x) = x
    BetaDistribution dist(1.0, 1.0);

    assert(std::abs(dist.CDF(0.25) - 0.25) < EPS);
    assert(std::abs(dist.CDF(0.5) - 0.5) < EPS);
    assert(std::abs(dist.CDF(0.75) - 0.75) < EPS);

    assert(std::abs(dist.Quantile(0.25) - 0.25) < EPS);
    assert(std::abs(dist.Quantile(0.5) - 0.5) < EPS);
    assert(std::abs(dist.Quantile(0.75) - 0.75) < EPS);
}

void TestBeta22()
{
    BetaDistribution dist(2.0, 2.0);

    auto expected = [](double x)
    {
        return 3.0 * x * x - 2.0 * x * x * x;
    };

    for (double x : { 0.1, 0.2, 0.5, 0.8 })
        assert(std::abs(dist.CDF(x) - expected(x)) < EPS);

    assert(std::abs(dist.Quantile(0.5) - expected(0.5)) < EPS);
}

void TestBeta25()
{
    BetaDistribution dist(2.0, 5.0);

    auto expected = [](double x)
    {
        return 1.0 - std::pow(1.0 - x, 5) * (1.0 + 5.0 * x);
    };

    for (double x : { 0.1, 0.2, 0.5, 0.8 })
        assert(std::abs(dist.CDF(x) - expected(x)) < EPS);
}

void TestBoundaries()
{
    BetaDistribution dist(2.0, 5.0);

    assert(dist.CDF(-1.0) == 0.0);
    assert(dist.CDF(0.0) == 0.0);
    assert(dist.CDF(1.0) == 1.0);
    assert(dist.CDF(2.0) == 1.0);

    assert(dist.Quantile(0.0) == 0.0);
    assert(dist.Quantile(1.0) == 1.0);
}

void TestSymmetry()
{
    BetaDistribution first(2.0, 5.0);
    BetaDistribution second(5.0, 2.0);

    for (double x : { 0.1, 0.2, 0.4, 0.5, 0.8, 0.9 })
    {
        double lhs = first.CDF(x);
        double rhs = 1.0 - second.CDF(1.0 - x);

        assert(std::abs(lhs - rhs) < EPS);
    }
}

void TestQuantileConsistency()
{
    BetaDistribution dist(2.0, 5.0);

    for (double p : {0.01, 0.1, 0.25, 0.5, 0.75, 0.9, 0.99})
    {
        double x = dist.Quantile(p);
        assert(std::abs(dist.CDF(x) - p) < EPS);
    }
}

int main()
{
    TestUniform();
    TestBeta22();
    TestBeta25();
    TestBoundaries();
    TestSymmetry();
    TestQuantileConsistency();

    std::println("All tests passed!");

    return 0;
}
