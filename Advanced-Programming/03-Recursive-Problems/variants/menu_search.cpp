#include <iostream>
#include <string>
#include <vector>
#include <cmath>

using namespace std;

struct food {
    string name;
    int price;
    bool check;
};
int maxPrice(int x, int r) { return 100 / x * r * 10 / 11; }

void reWrite(vector<string> &currentCombo, vector<string> &bestCombo) {
    bestCombo.clear();
    for (int i = 0; i < currentCombo.size(); i++)
        bestCombo.push_back(currentCombo[i]);
}
void bestPurchase(int maxValue, int leastBuy, int &currentMoney, vector<string> &currentCombo,
                  vector<food> foods, int i, int &best, vector<string> &bestCombo) {
    if (i >= foods.size())
        return;
    if (currentMoney + foods[i].price > maxValue) {
        bestPurchase(maxValue, leastBuy, currentMoney, currentCombo, foods, i + 1, best, bestCombo);
    } else {
        currentCombo.push_back(foods[i].name);
        currentMoney += foods[i].price;
        if (currentMoney > leastBuy) {
            if (best < currentMoney) {
                best = currentMoney;
                reWrite(currentCombo, bestCombo);
            }
        }
        bestPurchase(maxValue, leastBuy, currentMoney, currentCombo, foods, i + 1, best, bestCombo);
        currentCombo.pop_back();
        currentMoney -= foods[i].price;
        bestPurchase(maxValue, leastBuy, currentMoney, currentCombo, foods, i + 1, best, bestCombo);
    }
    return;
}

int main() {
    int n, discountPercent, leastBuy, maxDiscount, currentMoney = 0, idx = 0, best = 0;
    cin >> n >> discountPercent >> leastBuy >> maxDiscount;

    vector<food> foods(n);
    vector<string> currentCombo, bestCombo;

    for (int i = 0; i < n; i++)
        cin >> foods[i].name >> foods[i].price;

    int maxValue = maxPrice(discountPercent, maxDiscount);

    bestPurchase(maxValue, leastBuy, currentMoney, currentCombo, foods, idx, best, bestCombo);

    for (int i = 0; i < bestCombo.size(); i++)
        cout << bestCombo[i] << endl;

    return 0;
}
