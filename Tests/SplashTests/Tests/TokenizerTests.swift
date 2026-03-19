/**
 *  Splash
 *  Copyright (c) John Sundell 2018
 *  MIT license - see LICENSE.md
 */

import Foundation
import XCTest
import Splash

final class TokenizerTests: SyntaxHighlighterTestCase {
    func testLargeTokenDoesNotOverflowStack() {
        // Regression test: the original Tokenizer.Iterator.next() recursed once
        // per character, overflowing background thread stacks (~544KB on macOS)
        // around 355 characters. The iterative fix keeps stack depth O(1).
        let sizes = [400, 1000, 5000]

        for size in sizes {
            let longCode = String(repeating: "a", count: size)
            let expectation = expectation(description: "highlight \(size) chars")

            let thread = Thread {
                let highlighter = SyntaxHighlighter(format: OutputFormatMock(builder: OutputBuilderMock()))
                let components = highlighter.highlight(longCode)
                XCTAssertFalse(components.isEmpty, "Expected non-empty output for \(size) chars")
                expectation.fulfill()
            }
            thread.stackSize = 512 * 1024  // 512KB, matches background thread size
            thread.start()

            wait(for: [expectation], timeout: 10)
        }
    }
}
