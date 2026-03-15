//
//  Flow_TranslateTests.swift
//  Flow TranslateTests
//
//  Created by Zixin on 2026/3/1.
//

import Testing
@testable import Flow_Translate

struct Flow_TranslateTests {
    @Test func rootTabsExposeExpectedOrder() async throws {
        #expect(RootTab.allCases == [.translate, .history, .settings])
    }

    @Test func subscriptionTiersExposeExpectedSummaries() async throws {
        #expect(SubscriptionTier.free.summary == "Apple Translate")
        #expect(SubscriptionTier.pro.summary == "LLM Pro")
    }
}
