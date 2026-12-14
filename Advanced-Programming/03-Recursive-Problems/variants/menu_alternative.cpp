#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;

void get_menu(int number_of_foods, vector<pair<string, int>> &food_items) {
    for (int i = 0; i < number_of_foods; i++) {
        string food_name;
        cin >> food_name;
        int price;
        cin >> price;
        food_items.push_back(make_pair(food_name, price));
    }
}

int find_max_purchase(int discount_percentage, int min_order, int max_discount) {
    int max_purchase = (100 * max_discount) / discount_percentage * 10 / 11;
    return max_purchase;
}

void overwrite_vector(vector<pair<string, int>> &best_items,
                      vector<pair<string, int>> &final_best_items) {
    final_best_items.clear();
    for (int i = 0; i < best_items.size(); i++) {
        final_best_items.push_back(best_items[i]);
    }
}

int find_best_items(int check_index, int &total, int &best, int number_of_foods, int max_purchase,
                    vector<pair<string, int>> food_items, vector<pair<string, int>> &best_items,
                    vector<pair<string, int>> &final_best_items) {
    int overwrite_was_done = 0;
    if (check_index >= number_of_foods) {
        return best;
    } else {
        if (total + food_items[check_index].second <= max_purchase) {
            total = total + food_items[check_index].second;
            best_items.push_back(food_items[check_index]);
            if (best < total) {
                best = total;
                overwrite_vector(best_items, final_best_items);
                int overwrite_was_done = 1;
            }
            find_best_items(check_index + 1, total, best, number_of_foods, max_purchase, food_items,
                            best_items, final_best_items);
            total = total - food_items[check_index].second;
            best_items.pop_back();
            if (overwrite_was_done == 1) {
                final_best_items.pop_back();
            }
            find_best_items(check_index + 1, total, best, number_of_foods, max_purchase, food_items,
                            best_items, final_best_items);

        } else {
            // cout << "total: " << total << endl;
            find_best_items(check_index + 1, total, best, number_of_foods, max_purchase, food_items,
                            best_items, final_best_items);
        }

        return best;
    }
}
int main() {
    int number_of_foods;
    cin >> number_of_foods;
    int discount_percentage;
    cin >> discount_percentage;
    int min_order;
    cin >> min_order;
    int max_discount;
    cin >> max_discount;
    int max_purchase = find_max_purchase(discount_percentage, min_order, max_discount);
    if (max_purchase < min_order) {
        cout << "No items can be purchased!" << endl;
        return 0;
    }
    vector<pair<string, int>> food_items;
    get_menu(number_of_foods, food_items);
    vector<pair<string, int>> best_items;
    vector<pair<string, int>> final_best_items;
    int check_index = 0;
    int total = 0;
    int best = 0;
    best = find_best_items(check_index, total, best, number_of_foods, max_purchase, food_items,
                           best_items, final_best_items);
    for (int i = 0; i < final_best_items.size(); i++) {
        cout << final_best_items[i].first << endl;
    }
    // cout<< "best: " << best << endl;
    // cout<< "max_purchase: " << max_purchase << endl;
}
