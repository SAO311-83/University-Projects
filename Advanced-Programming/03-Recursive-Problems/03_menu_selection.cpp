#include <iostream>
#include <string>
#include <vector>
#include <cmath>
#include <sstream>

using namespace std;

struct food {
    string name;
    int price;
    bool check;
};

int maxPrice(int x, int r) { return 100 / x * r * 10 / 11; }

void reWrite(vector<string> &currentCombo, vector<string> &bestCombo) { bestCombo = currentCombo; }
void checkError(bool check) {
    if (!check)
        cout << "No eligible purchase." << endl;
    return;
}
void bestPurchase(int maxValue, int leastBuy, int &currentMoney, vector<string> &currentCombo,
                  vector<food> foods, int i, int &best, vector<string> &bestCombo, bool &check) {
    if (i >= foods.size()) {
        return;
    }
    if (currentMoney + foods[i].price > maxValue) {
        bestPurchase(maxValue, leastBuy, currentMoney, currentCombo, foods, i + 1, best, bestCombo,
                     check);
    } else {
        currentCombo.push_back(foods[i].name);
        currentMoney += foods[i].price;
        if (currentMoney > leastBuy) {
            if (best < currentMoney) {
                best = currentMoney;
                reWrite(currentCombo, bestCombo);
                check = 1;
            }
        }
        bestPurchase(maxValue, leastBuy, currentMoney, currentCombo, foods, i + 1, best, bestCombo,
                     check);
        currentCombo.pop_back();
        currentMoney -= foods[i].price;
        bestPurchase(maxValue, leastBuy, currentMoney, currentCombo, foods, i + 1, best, bestCombo,
                     check);
    }
    return;
}

void readInput(int &n, int &discountPercent, int &leastBuy, int &maxDiscount, vector<food> &foods) {
    string line;

    getline(cin, line);
    istringstream iss(line);
    iss >> n >> discountPercent >> leastBuy >> maxDiscount;

    foods.resize(n);
    for (int i = 0; i < n; i++) {
        getline(cin, line);
        istringstream itemStream(line);
        itemStream >> foods[i].name >> foods[i].price;
    }
}

int main() {
    int n, discountPercent, leastBuy, maxDiscount;
    int currentMoney = 0, idx = 0, best = 0;
    bool check;

    vector<food> foods;
    vector<string> currentCombo, bestCombo;

    readInput(n, discountPercent, leastBuy, maxDiscount, foods);

    int maxValue = maxPrice(discountPercent, maxDiscount);

    bestPurchase(maxValue, leastBuy, currentMoney, currentCombo, foods, idx, best, bestCombo,
                 check);

    for (const string &item : bestCombo)
        cout << item << endl;
    checkError(check);
    return 0;
}
