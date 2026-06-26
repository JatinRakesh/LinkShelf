//
//  tippujar.swift
//  LinkStore
//
//  Created by Jatin Rakesh on 26/6/26.
//

import Foundation
import Combine
import StoreKit
import SwiftUI 

@MainActor
final class TipJarStore: ObservableObject {
    @Published var products: [Product] = []
    @Published var message: String?

    private let productIDs = [
        "com.jatin.linkshelf.tip.small",
        "com.jatin.linkshelf.tip.medium",
        "com.jatin.linkshelf.tip.large",
        "com.jatin.linkshelf.tip.mega"
    ]

    func loadProducts() async {
        do {
            let fetchedProducts = try await Product.products(for: productIDs)

            products = fetchedProducts.sorted { first, second in
                first.price < second.price
            }
        } catch {
            message = "could not load tip jar >.<"
            print("failed to load products:", error)
        }
    }

    func buy(_ product: Product) async {
        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verificationResult):
                switch verificationResult {
                case .verified(let transaction):
                    await transaction.finish()
                    message = "thank you for supporting LinkShelf :3"

                case .unverified:
                    message = "purchase could not be verified >.<"
                }

            case .userCancelled:
                message = "tip cancelled, no worries silly goose"

            case .pending:
                message = "purchase is pending"

            @unknown default:
                message = "something weird happened dkajlsjdlad"
            }
        } catch {
            message = "purchase failed >.<"
            print("purchase failed:", error)
        }
    }
}


struct TipJarView: View {
    @StateObject private var tipStore = TipJarStore()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "heart.fill")
                Text("Support LinkShelf")
                    .font(.title2)
                    .bold()
            }

            Text("Drop a tiny tip if you think this app helps! :3")
                .foregroundStyle(.secondary)

            if tipStore.products.isEmpty {
                ProgressView("loading tip jar...")
                    .padding(.top, 8)
            } else {
                ForEach(tipStore.products) { product in
                    Button {
                        Task {
                            await tipStore.buy(product)
                        }
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(product.displayName)
                                    .font(.headline)

                                Text(product.description)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text(product.displayPrice)
                                .bold()
                        }
                        .padding(10)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }

            if let message = tipStore.message {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
        .padding(18)
        .frame(width: 360)
        .task {
            await tipStore.loadProducts()
        }
    }
}
