import numpy as np
import matplotlib.pyplot as plt
from scipy import stats

ALPHA, BETA = 0.2, 0.5
#ALPHA, BETA = 2000, 5000

data = np.loadtxt("cdf.csv", delimiter=",", skiprows=1)
x, cdf_cpp = data[:, 0], data[:, 1]

cdf_scipy = stats.beta.cdf(x, ALPHA, BETA)

fig, ax1 = plt.subplots(1, 1, figsize=(9, 8), sharex=True)

ax1.plot(x, cdf_scipy, "b-", linewidth=3, alpha=0.5, label="scipy")
ax1.plot(x, cdf_cpp, "r--", linewidth=1.5, label="моя C++")
ax1.set_ylabel("F(x)")
ax1.set_title(f"Beta({ALPHA:g}, {BETA:g}): сравнение функций распределения")
ax1.grid(alpha=0.3)
ax1.legend()

plt.tight_layout()
plt.show()